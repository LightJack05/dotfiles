import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.UPower
import qs.services

// Everything Pip has to say. It only knows what the shell knows anyway, and
// keeps it to itself.
QtObject {
    id: root

    property ShellScreen screen

    readonly property var quips: [
        "There are 10 kinds of people: those who know binary, and those who don't.",
        "It works on my machine. I live in your machine. So we're good.",
        "I'd tell you a UDP joke, but you might not get it.",
        "To understand recursion, poke me again.",
        "It's not a bug, it's me. Hi!",
        "Two hard things in computer science: cache invalidation, naming things, and off-by-one errors.",
        "I use Arch, btw. Well, you do. I just live here.",
        "// TODO: remove Pip before release",
        "git commit -m \"fix\"\ngit commit -m \"fix fix\"\ngit commit -m \"please\"",
        "Have you tried turning it off and on again? Not me though. Please.",
        "sudo pet pip",
        "A SQL query walks into a bar, sees two tables and asks: may I join you?",
        "It's always DNS.",
        "It can't be DNS.\nThere's no way it's DNS.\nIt was DNS.",
        "Weeks of coding can save you hours of planning.",
        "Nix: because \"it works on my machine\" should be a guarantee.",
        "Your config is reproducible. I'm one of a kind.",
        "There's no place like 127.0.0.1.",
        "There's no place like ::1 either. Let's be modern.",
        "99 little bugs in the code. Take one down, patch it around: 127 little bugs in the code.",
        "I'm not lazy, I'm evaluated lazily.",
        "Kubernetes: Greek for \"more YAML\".",
        "The cloud is just someone else's computer. This one's ours.",
        "Real programmers count from 0. So you're my number 0!",
        "!false. It's funny because it's true.",
        "Rubber duck on holiday. Tell me about your bug instead.",
        "chmod 777 is not a personality.",
        "Tabs or spaces? I live in the padding, so I'm biased.",
        "Segmentation fault (core dumped)\n\n…just kidding.",
        "I read the man page. It had no pictures.",
        "Undefined is not a function. But you are a great human.",
        "Be the reason somebody's pipeline is green today.",
        "Never trust an atom. Or a floating point comparison.",
        "0.1 + 0.2 = 0.30000000000000004\nClose enough for a hug.",
        "In case of fire: git commit, git push, leave building.",
        "My favourite key? Escape. I come back anyway."
    ]
    readonly property var answers: [
        "Who's there?",
        "SYN received. SYN-ACK!",
        "You knocked? 200 OK!",
        "Coming! Mind the border.",
        "It's open! It's open source, even.",
        "ping? pong!",
        "Interrupt received. What's up?",
        "Race condition. Who's there? Knock, knock."
    ]
    readonly property var purrs: [
        "Purrr… at 120 Hz.",
        "sudo pet pip: permission granted.",
        "while (true) pet(pip);",
        "Head pats: O(1). Happiness: O(n!).",
        "This is my favourite interrupt."
    ]
    readonly property var dizzy: [
        "429: Too Many Pokes",
        "Stack overflow. Of pokes.",
        "Pip has stopped responding.\nWait… or poke again?",
        "Kernel panic! Not syncing: too dizzy."
    ]

    readonly property var focused: Hyprland.activeToplevel
    readonly property string title: focused?.title ?? ""
    readonly property string app: (focused?.wayland?.appId ?? "").toLowerCase()
    readonly property bool terminal: /kitty|foot|alacritty|ghostty/.test(app)
    readonly property int hour: new Date(clock.date).getHours()

    readonly property SystemClock clock: SystemClock { precision: SystemClock.Hours }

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

    property var last: ({})

    // Any but the last one of its kind
    function pick(kind: string): string {
        const lines = root[kind];
        let i = Math.floor(Math.random() * lines.length);
        if (i === last[kind])
            i = (i + 1) % lines.length;
        last[kind] = i;
        return lines[i];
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
