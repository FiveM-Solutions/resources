window.LoadingConfig = {
    // Server identity shown on the loading screen
    serverName: 'Cadburry Scripts',
    serverLogo: 'https://i.ibb.co/k6MPLz4k/cadtransparent.png',

    // Visual theme + accent (theme: midnight | vice | tactical | mono)
    theme: 'midnight',
    accent: 'FF388CF9',

    // Decorative overlays / behaviour
    grain: true,
    scanlines: false,
    kenBurns: true,
    showMusicPlayer: true,
    slideshowSpeed: 7, // seconds per slide

    // Background slideshow images
    carousel: {
        images: [
            { src: 'https://r2.fivemanage.com/DkWElkbuZtHbF1bHE3T9Q/image4.png', alt: 'Scene 1' },
            { src: 'https://r2.fivemanage.com/DkWElkbuZtHbF1bHE3T9Q/image3.png', alt: 'Scene 2' },
            { src: 'https://r2.fivemanage.com/DkWElkbuZtHbF1bHE3T9Q/image7.png', alt: 'Scene 3' },
            { src: 'https://r2.fivemanage.com/DkWElkbuZtHbF1bHE3T9Q/image.png', alt: 'Scene 4' },
            { src: 'https://r2.fivemanage.com/DkWElkbuZtHbF1bHE3T9Q/image5.png', alt: 'Scene 5' },
            { src: 'https://r2.fivemanage.com/DkWElkbuZtHbF1bHE3T9Q/image6.png', alt: 'Scene 6' },
        ],
    },

    // Music tracks, used by BOTH the loading screen and the character-screen player.
    musics: [
        { name: 'Ambient Drive', artist: 'ArtistX', image: 'music/placeholder.png', url: 'music/music1.mp3', volume: 0.1 },
        { name: 'Neon Nights', artist: 'ArtistX', image: 'music/placeholder.png', url: 'music/music2.mp3', volume: 0.1 },
    ],

    // Social buttons in the header (leave blank to hide)
    discordUrl: 'https://discord.gg/qxGPARNwNP',
    instagramUrl: 'https://discord.gg/qxGPARNwNP',
    websiteUrl: 'https://discord.gg/qxGPARNwNP',

    // Progress stage labels shown next to the logo progress widget
    stages: [
        { from: 0, to: 4, label: 'CONNECTING TO ENDPOINT' },
        { from: 4, to: 9, label: 'HANDSHAKE · AUTHENTICATING IDENTITY' },
        { from: 9, to: 14, label: 'NEGOTIATING SESSION KEYS' },
        { from: 14, to: 62, label: 'DOWNLOADING SERVER RESOURCES' },
        { from: 62, to: 78, label: 'VERIFYING ASSET INTEGRITY' },
        { from: 78, to: 88, label: 'INITIALIZING WORLD STATE' },
        { from: 88, to: 95, label: 'STARTING CLIENT SCRIPTS' },
        { from: 95, to: 100, label: 'SYNCHRONIZING WITH HOST' },
    ],
};
