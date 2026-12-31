pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.UPower
import qs.services

// Everything Pip has to say. It only knows what the shell knows anyway, and
// keeps it to itself.
Singleton {
    id: root

    readonly property ShellScreen screen: Quickshell.screens.find(s => s.name === Monitors.focused) ?? null

    // By occasion: quips, purrs, answers, dizzy, cookies and here for Pip itself, the
    // others for the windows it visits
    readonly property var phrases: JSON.parse(file.text())

    readonly property FileView file: FileView {
        path: Quickshell.shellPath("data/pip.json")
        blockLoading: true
    }

    readonly property var focused: Hyprland.activeToplevel
    readonly property string title: focused?.title ?? ""
    readonly property string app: (focused?.wayland?.appId ?? "").toLowerCase()
    readonly property bool terminal: /kitty|foot|alacritty|ghostty/.test(app)
    readonly property int hour: new Date(clock.date).getHours()

    readonly property bool late: hour >= 23 || hour < 6

    // Its timer stands still during suspend. By the hour, Pip would sleep on for up
    // to an hour after waking the machine.
    readonly property SystemClock clock: SystemClock { precision: SystemClock.Minutes }

    // Clippy's department. An action answers with what it returns.
    readonly property var tips: [
        {
            id: "battery",
            urgent: true,
            when: () => UPower.onBattery && UPower.displayDevice.isLaptopBattery && UPower.displayDevice.percentage < 0.3 && PowerProfiles.profile !== PowerProfile.PowerSaver,
            text: () => `It looks like you're running on fumes: ${Math.round(UPower.displayDevice.percentage * 100)}%. Shall I turn the power down?`,
            actions: [{ label: "Save power", run: () => { PowerProfiles.profile = PowerProfile.PowerSaver; return "Done. Thinking… slower… now."; } }]
        },
        {
            id: "notifications",
            urgent: true,
            when: () => Notifs.all.length >= 6,
            text: () => `It looks like you're ignoring ${Notifs.all.length} notifications. Shall we pretend you read them?`,
            actions: [
                { label: "Clear them", run: () => { Notifs.clear(); return "What notifications?"; } },
                { label: "Show me", run: () => { Notifs.panelOpen = true; return ""; } }
            ]
        },
        {
            id: "night",
            urgent: true,
            when: () => root.hour < 5,
            text: () => "It looks like you're still awake. The bug will be there tomorrow. I'll watch it.",
            actions: [{ label: "Lock and sleep", run: () => { Apps.run("lock-screen || hyprlock"); return "Good night!"; } }, { label: "One more commit", run: () => "That's what you said two commits ago." }]
        },
        {
            id: "crowd",
            when: () => root.screen !== null && Monitors.windows(root.screen).length >= 5,
            text: () => `It looks like you're building a mosaic: ${Monitors.windows(root.screen).length} windows here. Want some fresh air?`,
            actions: [{ label: "Empty workspace", run: () => { Hyprland.dispatch("hl.dsp.focus({ workspace = \"empty\" })"); return "Ahh. Space."; } }]
        },
        {
            id: "vim",
            when: () => root.terminal && /\bn?vim?\b/i.test(root.title),
            text: () => "It looks like you're trying to exit Vim. Would you like help?",
            actions: [{ label: "Yes, please", run: () => "Escape, then :q!\nTell the others I made it out." }, { label: "I live here now", run: () => "Welcome home. :w" }]
        },
        {
            id: "terminal",
            when: () => root.terminal,
            text: () => "It looks like you're using a terminal. Would you like to look busy?",
            actions: [{ label: "Look busy", run: () => { Hyprland.dispatch("hl.dsp.global(\"quickshell:mission-control\")"); return ""; } }]
        },
        {
            id: "review",
            when: () => /pull request|merge request/i.test(root.title),
            text: () => "It looks like you're reviewing code. May I suggest \"LGTM\"?",
            actions: [{ label: "Copy LGTM", run: () => { Apps.copy("LGTM"); return "In your clipboard. I didn't read it either."; } }]
        },
        {
            id: "video",
            when: () => /youtube|twitch|netflix/i.test(root.title) && !/music/i.test(root.title),
            text: () => "It looks like you're doing research.",
            actions: [{ label: "Yes, research", run: () => "Of course. I saw nothing." }]
        },
        {
            id: "music",
            when: () => Players.playing,
            text: () => "It looks like you're coding to music. Does this one compile?",
            actions: [{ label: "It slaps", run: () => "Exit code 0!" }, { label: "Skip it", run: () => { if (Players.player?.canGoNext) Players.player.next(); return "Garbage collected."; } }]
        },
        {
            id: "quiet",
            when: () => !Players.playing && Players.player !== null && Players.player.canPlay,
            text: () => "It looks like it's quiet in here. A little music?",
            actions: [{ label: "Play", run: () => { Players.player.play(); return "♪"; } }]
        },
        {
            id: "wallpaper",
            when: () => Wallpapers.available && root.screen !== null && Monitors.empty(root.screen),
            text: () => "It looks like you're admiring the wallpaper. Another one?",
            actions: [{ label: "Next one", run: () => { Wallpapers.next(); return "Ooh. I'd live there."; } }]
        },
        {
            id: "emoji",
            when: () => true,
            text: () => "Did you know? SUPER + . opens the emoji picker. For very serious commit messages.",
            actions: [{ label: "Try it", run: () => { Pickers.open = "EmojiGrid"; return ""; } }]
        },
        {
            id: "calculator",
            when: () => true,
            text: () => "Did you know? Type = in the launcher and it does your maths.",
            actions: [{ label: "Open it", run: () => { Pickers.open = "Launcher"; return ""; } }]
        },
        {
            id: "clipboard",
            when: () => true,
            text: () => "Did you know? SUPER + V remembers what you copied. Even that.",
            actions: [{ label: "Look", run: () => { Pickers.open = "Clips"; return ""; } }]
        }
    ]

    // What is left to say of every kind, shuffled like a deck of cards, so that
    // nothing comes twice before everything was said.
    property var decks: ({})
    property var last: ({})

    function pick(kind: string): string {
        let deck = decks[kind] ?? [];
        if (deck.length === 0) {
            deck = [...phrases[kind]];
            for (let i = deck.length - 1; i > 0; i--) {
                const j = Math.floor(Math.random() * (i + 1));
                [deck[i], deck[j]] = [deck[j], deck[i]];
            }
            // Not the same one right after shuffling
            if (deck.length > 1 && deck[deck.length - 1] === last[kind])
                deck.unshift(deck.pop());
            decks[kind] = deck;
        }
        last[kind] = deck.pop();
        return last[kind];
    }

    // The tips told recently, oldest first
    property var told: []

    // Something fitting that wasn't said lately, what matters first.
    function tip(): var {
        const fitting = tips.filter(t => t.when());
        const fresh = fitting.filter(t => !told.includes(t.id));
        const urgent = fresh.find(t => t.urgent);
        const choice = urgent ?? fresh[Math.floor(Math.random() * Math.min(3, fresh.length))]
            ?? fitting.sort((a, b) => told.indexOf(a.id) - told.indexOf(b.id))[0];
        told = [...told.filter(id => id !== choice.id), choice.id].slice(-8);
        return { text: choice.text(), actions: choice.actions };
    }
}
