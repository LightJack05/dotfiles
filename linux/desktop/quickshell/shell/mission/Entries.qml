pragma Singleton

import QtQuick
import Quickshell
import qs.config
import qs.services

// Turns what runs into entries for the lists, with what one can do to it.
Singleton {
    id: root

    readonly property string user: Quickshell.env("USER")

    function stateColor(state: string): color {
        return { running: Theme.green, failed: Theme.red, crashed: Theme.red, paused: Theme.yellow, "in shutdown": Theme.yellow, restarting: Theme.yellow }[state] ?? Theme.textDim;
    }

    function terminal(command: string): void {
        // Stay open, or an error would be gone before one can read it.
        Apps.run(`kitty sh -c ${Apps.quote(command + '; echo; echo "Press Enter to close"; read -r _')}`);
    }

    function process(p: var): var {
        const kill = signal => () => System.act(`p${p.pid}`, ["kill", `-${signal}`, p.pid]);
        const mine = p.user === root.user || root.user.startsWith(p.user.replace(/\+$/, ""));
        return {
            key: `p${p.pid}`,
            name: p.name,
            detail: p.command,
            color: Theme.heat(p.cpu / 100),
            hint: `${p.command.slice(0, 300)}\nPID ${p.pid}, started by ${p.user}`,
            cells: [p.pid, System.size(p.memory), `${p.cpu.toFixed(1)}%`],
            // Others need root.
            actions: mine ? [
                { text: "End", icon: 0xf0156, danger: true, run: kill("TERM") },
                { text: "Force", hint: "Kill it at once, unsaved work is lost", icon: 0xf140b, danger: true, run: kill("KILL") }
            ] : []
        };
    }

    function service(s: var): var {
        const key = `s${s.scope}${s.name}`;
        const unit = `${s.name}.service`;
        // For those of the system, polkit asks for the password.
        const act = verb => () => System.act(key, ["systemctl", `--${s.scope}`, verb, unit]);
        const logs = { text: "Logs", icon: 0xf09ed, run: () => root.terminal(`journalctl ${s.scope === "user" ? "--user " : ""}-u ${Apps.quote(unit)} -n 200 -f`) };
        return {
            key,
            name: s.name,
            detail: s.detail,
            color: stateColor(s.state),
            hint: `${s.detail}\n${s.scope === "user" ? "Your own service" : "Service of the system"}, ${s.state}`,
            cells: [s.scope === "user" ? "You" : "System", s.state],
            actions: s.state === "failed" ? [
                logs,
                { text: "Restart", icon: 0xf0709, run: act("restart") },
                { text: "Clear", hint: "Forget that it failed", icon: 0xf012c, run: act("reset-failed") }
            ] : [
                logs,
                { text: "Restart", icon: 0xf0709, danger: true, run: act("restart") },
                { text: "Stop", icon: 0xf04db, danger: true, run: act("stop") }
            ]
        };
    }

    function container(c: var, stats: var): var {
        const key = `c${c.engine}${c.name}`;
        const act = (...words) => () => System.act(key, [c.engine, ...words, c.name]);
        const name = Apps.quote(c.name);
        const usage = stats[key];
        const live = ["running", "paused", "restarting"].includes(c.state);
        return {
            key,
            name: c.name,
            detail: [c.image, c.ports].filter(t => t).join("  ·  "),
            color: stateColor(c.state),
            hint: `${c.image}\n${c.status}${c.ports ? "\n" + c.ports.split(", ").join("\n") : ""}\nRuns in ${c.engine}`,
            cells: [c.status, usage?.memory ?? "", usage?.cpu ?? ""],
            actions: c.state === "paused" ? [
                { text: "Resume", icon: 0xf040a, run: act("unpause") },
                { text: "Stop", icon: 0xf04db, danger: true, run: act("stop") }
            ] : live ? [
                { text: "", hint: "Show the logs", icon: 0xf09ed, run: () => root.terminal(`${c.engine} logs -n 200 -f ${name}`) },
                { text: "Shell", icon: 0xf018d, run: () => root.terminal(`${c.engine} exec -it ${name} sh -c 'command -v bash >/dev/null && exec bash || exec sh'`) },
                { text: "", hint: "Restart", icon: 0xf0709, danger: true, run: act("restart") },
                { text: "Stop", icon: 0xf04db, danger: true, run: act("stop") }
            ] : [
                { text: "", hint: "Show the logs", icon: 0xf09ed, run: () => root.terminal(`${c.engine} logs -n 200 ${name}`) },
                { text: "Start", icon: 0xf040a, run: act("start") },
                { text: "Remove", icon: 0xf01b4, danger: true, run: act("rm") }
            ]
        };
    }

    function machine(m: var): var {
        const key = `m${m.uri}${m.name}`;
        const act = (...words) => () => System.act(key, ["virsh", "-c", m.uri, ...words, m.name]);
        const running = m.state === "running";
        return {
            key,
            name: m.name,
            detail: m.uri === "qemu:///session" ? "Your own machine" : "Machine of the system",
            color: stateColor(m.state),
            hint: `${m.name} is ${m.state}\n${m.cpus} processors, ${System.size(m.memory)} memory\n${m.uri}`,
            cells: [m.state, m.cpus, System.size(m.memory), running ? `${Math.round(m.cpu)}%` : ""],
            actions: running ? [
                { text: "Open", icon: 0xf0379, run: () => Apps.run(`virt-viewer -c ${Apps.quote(m.uri)} --domain-name ${Apps.quote(m.name)}`) },
                { text: "", hint: "Pause", icon: 0xf03e4, run: act("suspend") },
                { text: "Shut down", icon: 0xf0425, danger: true, run: act("shutdown") },
                { text: "", hint: "Force off, like pulling the plug", icon: 0xf140b, danger: true, run: act("destroy") }
            ] : m.state === "paused" ? [
                { text: "Resume", icon: 0xf040a, run: act("resume") },
                { text: "Force off", icon: 0xf140b, danger: true, run: act("destroy") }
            ] : [
                { text: "Start", icon: 0xf040a, run: act("start") }
            ]
        };
    }
}
