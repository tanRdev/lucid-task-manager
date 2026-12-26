import Foundation
import AppKit

struct ProcessDictionary {
    private static let dictionary: [String: (String, ProcessOrigin)] = [
        // Core macOS System Processes (Green - System)
        "kernel_task": ("macOS Kernel", .system),
        "launchd": ("System Launch Daemon", .system),
        "SystemUIServer": ("System UI Server", .system),
        "WindowServer": ("Window Manager", .system),
        "Dock": ("macOS Dock", .system),
        "Finder": ("macOS Finder", .system),
        "loginwindow": ("Login Window Manager", .system),
        "UserEventAgent": ("User Event Agent", .system),
        "mds": ("Spotlight Metadata Server", .system),
        "mds_stores": ("Spotlight Search Indexer", .system),
        "mdworker": ("Spotlight Worker", .system),
        "mdworker_shared": ("Spotlight Shared Worker", .system),
        "mdflagwriter": ("Spotlight Flag Writer", .system),
        "mdutil": ("Spotlight Utility", .system),
        "hidd": ("Human Interface Device Daemon", .system),
        "coreaudiod": ("Core Audio Daemon", .system),
        "bluetoothd": ("Bluetooth Daemon", .system),
        "blued": ("Bluetooth Server", .system),
        "airportd": ("WiFi Manager", .system),
        "notifyd": ("Notification Server", .system),
        "syslogd": ("System Logging Daemon", .system),
        "apsd": ("Apple Push Notification Service", .system),
        "securityd": ("Security Framework Daemon", .system),
        "opendirectoryd": ("Directory Services", .system),
        "configd": ("Configuration Daemon", .system),
        "networkd": ("Network Management Daemon", .system),
        "distnoted": ("Distributed Notification Service", .system),
        "coreservicesd": ("Core Services Daemon", .system),
        "CoreServicesUIAgent": ("Core Services UI Agent", .system),
        "fontd": ("Font Management Daemon", .system),
        "cfprefsd": ("Preferences Daemon", .system),
        "discoveryd": ("Network Discovery Daemon", .system),
        "nsurlsessiond": ("URL Session Daemon", .system),
        "nsurlstoraged": ("URL Storage Daemon", .system),
        "powerd": ("Power Management Daemon", .system),
        "thermald": ("Thermal Management", .system),
        "kernelmanagerd": ("Kernel Extension Manager", .system),
        "kextd": ("Kernel Extension Daemon", .system),
        "fseventsd": ("File System Events Daemon", .system),
        "revisiond": ("iCloud Versions Daemon", .system),
        "bird": ("iCloud Sync Daemon", .system),
        "cloudd": ("iCloud Daemon", .system),
        "cloudpaird": ("iCloud Device Pairing", .system),
        "AppleSpell": ("Spell Check Service", .system),
        "AirPlayUIAgent": ("AirPlay UI Agent", .system),
        "AirPlayXPCHelper": ("AirPlay Helper", .system),
        "accountsd": ("Accounts Framework", .system),
        "CalendarAgent": ("Calendar Background Agent", .system),
        "ContactsAgent": ("Contacts Background Agent", .system),
        "notificationcenterui": ("Notification Center UI", .system),
        "ControlCenter": ("Control Center", .system),
        "Control Center": ("Control Center", .system),
        "talagent": ("Time and Location Agent", .system),
        "LaterAgent": ("Notification Scheduling Agent", .system),
        "AppSSOAgent": ("App Single Sign-On Agent", .system),
        "CommCenter": ("Communication Center", .system),
        "corecaptured": ("Core Capture Daemon", .system),
        "ScopedBookmarkAgent": ("Bookmark Scope Agent", .system),
        "ViewBridgeAuxiliary": ("View Bridge Service", .system),
        "WiFiAgent": ("WiFi Agent", .system),
        "sharingd": ("Sharing Services Daemon", .system),
        "rapportd": ("Continuity Daemon", .system),
        "imagent": ("iMessage Agent", .system),
        "SafariBookmarksSyncAgent": ("Safari Bookmarks Sync", .system),
        "findmydeviced": ("Find My Device Daemon", .system),
        "softwareupdated": ("Software Update Daemon", .system),
        "storedownloadd": ("App Store Download Manager", .system),
        "trustd": ("Certificate Trust Daemon", .system),
        "gamecontrollerd": ("Game Controller Daemon", .system),
        "displaypolicyd": ("Display Policy Daemon", .system),
        "displayservicesd": ("Display Services Daemon", .system),
        "secinitd": ("Security Initialization", .system),
        "secd": ("Security Daemon", .system),
        "authd": ("Authorization Daemon", .system),
        "lsd": ("Launch Services Daemon", .system),
        "iconservicesd": ("Icon Services Daemon", .system),
        "iconservicesagent": ("Icon Services Agent", .system),
        "symptomsd": ("Network Symptoms Daemon", .system),
        "networkserviceproxy": ("Network Service Proxy", .system),
        "socketfilterfw": ("Application Firewall", .system),
        "tccd": ("Privacy Preferences Daemon", .system),
        "locationd": ("Location Services Daemon", .system),
        "warmd": ("System Warmup Daemon", .system),
        "watchdogd": ("Watchdog Daemon", .system),
        "keybagd": ("Keychain Keybag Daemon", .system),
        "deleted": ("Deleted Process Cache", .system),
        "amfird": ("App Management Framework", .system),
        "appstoreagent": ("App Store Agent", .system),
        "AssetCacheLocatorService": ("Content Cache Locator", .system),
        "biometrickitd": ("Touch ID & Face ID Manager", .system),
        "calaccessd": ("Calendar Access Daemon", .system),
        "CategoriesService": ("Content Categories Service", .system),
        "cloudphotod": ("iCloud Photos Daemon", .system),
        "colorsync.displayservices": ("ColorSync Display Services", .system),
        "ContextStoreAgent": ("Context Store Agent", .system),
        "coreduetd": ("Core Duet Daemon", .system),
        "corekdld": ("Core Kernel Debug Link", .system),
        "corespeechd": ("Core Speech Daemon", .system),
        "CoreLocationAgent": ("Location Agent", .system),
        "CrashReporterSupportHelper": ("Crash Reporter Helper", .system),
        "familycircled": ("Family Sharing Daemon", .system),
        "fileproviderd": ("File Provider Daemon", .system),
        "FindMyFriend": ("Find My Friends Service", .system),
        "FMCore": ("Find My Core Service", .system),
        "identityservicesd": ("Identity Services Daemon", .system),
        "IMAutomaticHistoryDeletionAgent": ("Message History Cleaner", .system),
        "IMDPersistenceAgent": ("Message Persistence Agent", .system),
        "IMRemoteURLConnectionAgent": ("Message URL Agent", .system),
        "kbd": ("Keyboard Services", .system),
        "keyboardservicesd": ("Keyboard Services Daemon", .system),
        "languageassetd": ("Language Asset Daemon", .system),
        "mediaremoted": ("Media Remote Daemon", .system),
        "mediaserverd": ("Media Server Daemon", .system),
        "nearbyd": ("Nearby Interaction Daemon", .system),
        "netbiosd": ("NetBIOS Daemon", .system),
        "nfcd": ("NFC Daemon", .system),
        "parentalcontrolsd": ("Parental Controls", .system),
        "parsecd": ("Parsing Daemon", .system),
        "pbs": ("Pasteboard Server", .system),
        "pkd": ("Extension Manager", .system),
        "ProtectedCloudKeySyncing": ("iCloud Key Sync", .system),
        "quicklookd": ("Quick Look Daemon", .system),
        "QuickLookUIService": ("Quick Look UI Service", .system),
        "replayd": ("Screen Recording Service", .system),
        "sandboxd": ("Sandbox Daemon", .system),
        "searchpartyd": ("Spotlight Party Daemon", .system),
        "storeassetd": ("App Store Asset Manager", .system),
        "swcd": ("Software Update Control", .system),
        "SubmitDiagInfo": ("Diagnostic Submission", .system),
        "syncdefaultsd": ("Sync Defaults Daemon", .system),
        "sysmond": ("System Monitor Daemon", .system),
        "universalaccessd": ("Accessibility Daemon", .system),
        "universalaccessAuthWarn": ("Accessibility Warning", .system),
        "usbd": ("USB Daemon", .system),
        "useractivityd": ("User Activity Daemon", .system),
        "videosubscriptionsd": ("Video Subscriptions Service", .system),
        "wifip2pd": ("WiFi Peer-to-Peer", .system),
        "XprotectService": ("Malware Protection Service", .system),

        // Shell & Command Line (System)
        "zsh": ("Z Shell (Command Line)", .system),
        "bash": ("Bash Shell (Command Line)", .system),
        "sh": ("Bourne Shell (Command Line)", .system),
        "fish": ("Fish Shell (Command Line)", .system),

        // XProtect Services (Malware Protection)
        "XProtectPlugin": ("Malware Protection Plugin", .system),
        "XProtectPluginService": ("Malware Protection Plugin Service", .system),
        "XProtectRemediatorEngine": ("Malware Remediation Engine", .system),
        "XprotectFrameworkService": ("XProtect Framework Service", .system),

        // WiFi & Networking
        "wifivelocityd": ("WiFi Velocity Daemon", .system),
        "WiFiDiagnosticsAgent": ("WiFi Diagnostics Agent", .system),
        "WiFiProximityAgent": ("WiFi Proximity Agent", .system),
        "WiFiNetworkDiagnostics": ("WiFi Network Diagnostics", .system),
        "WiFiVelocityAgent": ("WiFi Velocity Agent", .system),

        // Weather Services
        "WeatherWidget": ("Weather Widget", .system),
        "weatherd": ("Weather Daemon", .system),
        "WeatherKitHelper": ("WeatherKit Helper", .system),
        "WeatherKitService": ("WeatherKit Service", .system),

        // Wallpaper & Desktop
        "WallpaperAgent": ("Wallpaper Agent", .system),
        "WallpaperService": ("Wallpaper Service", .system),
        "wallpaperd": ("Wallpaper Daemon", .system),
        "WallpaperExtension": ("Wallpaper Extension", .system),

        // Window Server & Graphics
        "WindowManager": ("Window Manager", .system),
        "windowserver": ("Window Server", .system),
        "com.apple.WindowManager": ("Window Manager Service", .system),

        // Siri & Intelligence
        "Siri": ("Siri Voice Assistant", .system),
        "SiriNCService": ("Siri Notification Center Service", .system),
        "assistant_service": ("Assistant Service", .system),
        "assistantd": ("Assistant Daemon", .system),
        "SiriKitService": ("SiriKit Service", .system),

        // Spotlight & Search
        "com.apple.mdworker": ("Spotlight Worker Process", .system),

        // Core Services
        "coresymbolicationd": ("Core Symbolication Daemon", .system),
        "coreTelephonyNotificationAgent": ("Telephony Notification Agent", .system),
        "CoreTimeActivity": ("Core Time Activity", .system),
        "CoreServicesAccountAgent": ("Core Services Account Agent", .system),

        // Privacy & Security
        "PrivacyAgent": ("Privacy Agent", .system),
        "PrivacyService": ("Privacy Service", .system),
        "privacyd": ("Privacy Daemon", .system),

        // Notification & Communications
        "NotificationCenter": ("Notification Center", .system),
        "com.apple.notificationcenterui": ("Notification Center UI", .system),
        "APNSAgent": ("Apple Push Notification Agent", .system),

        // iCloud Services
        "iCloudDrive": ("iCloud Drive", .system),
        "iCloudHelper": ("iCloud Helper", .system),
        "com.apple.iCloudHelper": ("iCloud Helper Service", .system),

        // System Extensions
        "SystemExtensionsHost": ("System Extensions Host", .system),
        "SystemMigrationd": ("System Migration Daemon", .system),
        "SystemPolicyAgent": ("System Policy Agent", .system),

        // Print Services
        "PrinterProxy": ("Printer Proxy", .system),
        "PrintingService": ("Printing Service", .system),
        "cupsd": ("CUPS Print Server", .system),

        // Updates & Maintenance
        "SoftwareUpdateNotificationManager": ("Software Update Notifications", .system),
        "mobileassetd": ("Mobile Asset Daemon", .system),
        "com.apple.MobileAsset": ("Mobile Asset Service", .system),

        // Dictation & Input
        "DictationIM": ("Dictation Input Method", .system),
        "com.apple.speech.synthesisserver": ("Speech Synthesis Server", .system),
        "TextInputSwitcher": ("Text Input Switcher", .system),

        // Continuity & Handoff
        "HandoffAgent": ("Handoff Agent", .system),
        "ContinuityAgent": ("Continuity Agent", .system),
        "com.apple.coreservices.uiagent": ("Core Services UI Agent", .system),

        // Dock & Launchpad
        "com.apple.dock.extras": ("Dock Extras", .system),
        "LaunchpadManager": ("Launchpad Manager", .system),

        // Finder Extensions
        "com.apple.quicklook": ("Quick Look Service", .system),
        "QLPreviewExtension": ("Quick Look Preview Extension", .system),

        // Misc System Services
        "AirDropAgent": ("AirDrop Agent", .system),
        "AirPortBaseStationAgent": ("AirPort Base Station Agent", .system),
        "appleh13camerad": ("Camera Daemon", .system),
        "BiomeAgent": ("Biome Agent", .system),
        "com.apple.Safari.History": ("Safari History Service", .system),
        "com.apple.Safari.SafeBrowsing.Service": ("Safari Safe Browsing", .system),
        "DesktopServicesHelper": ("Desktop Services Helper", .system),
        "diagnostics_agent": ("Diagnostics Agent", .system),
        "dprivacyd": ("Display Privacy Daemon", .system),
        "FamilyCircle": ("Family Circle Agent", .system),
        "Family Sharing": ("Family Sharing Service", .system),
        "FontValidatorService": ("Font Validator Service", .system),
        "GameCenterUIService": ("Game Center UI Service", .system),
        "geod": ("Location Services Daemon", .system),
        "HIDSystemServer": ("Human Interface Device Server", .system),
        "InstallAssistant": ("Install Assistant", .system),
        "IntentsExtension": ("Intents Extension", .system),
        "kernel": ("Kernel Process", .system),
        "KerberosAgent": ("Kerberos Authentication Agent", .system),
        "keyboardmigrator": ("Keyboard Migrator", .system),
        "LocalAuthenticationUIAgent": ("Local Authentication UI", .system),
        "MDCrashReportTool": ("Crash Report Tool", .system),
        "MRTd": ("Malware Removal Tool Daemon", .system),
        "MTLCompilerService": ("Metal Compiler Service", .system),
        "NetworkConfigAgent": ("Network Config Agent", .system),
        "PassbookUIService": ("Passbook UI Service", .system),
        "remoted": ("Remote Daemon", .system),
        "SafariCloudHistoryPushAgent": ("Safari Cloud History Push", .system),
        "screencaptureui": ("Screenshot UI", .system),
        "ScreenTimeAgent": ("Screen Time Agent", .system),
        "Security": ("Security Service", .system),
        "seserviced": ("System Events Service", .system),
        "SocialPushAgent": ("Social Push Agent", .system),
        "SpotlightIndexingAgent": ("Spotlight Indexing Agent", .system),
        "TelephonyUtilities": ("Telephony Utilities", .system),
        "TimeMachine": ("Time Machine", .system),
        "tmhelper": ("Time Machine Helper", .system),
        "TouchBarServer": ("Touch Bar Server", .system),
        "UserAccountAgent": ("User Account Agent", .system),
        "VoiceOver": ("VoiceOver Accessibility", .system),
        "WiFiVelocity": ("WiFi Velocity Service", .system),

        // User Applications (Yellow - User)
        "Safari": ("Safari Web Browser", .user),
        "Google Chrome": ("Chrome Web Browser", .user),
        "Google Chrome Helper": ("Chrome Helper Process", .user),
        "Chrome Helper": ("Chrome Helper Process", .user),
        "Firefox": ("Firefox Web Browser", .user),
        "Arc": ("Arc Web Browser", .user),
        "Brave Browser": ("Brave Web Browser", .user),
        "Mail": ("Mail Application", .user),
        "Messages": ("Messages Application", .user),
        "FaceTime": ("FaceTime Application", .user),
        "Photos": ("Photos Application", .user),
        "Music": ("Music Application", .user),
        "iTunes": ("iTunes Application", .user),
        "TV": ("Apple TV Application", .user),
        "Podcasts": ("Podcasts Application", .user),
        "Books": ("Books Application", .user),
        "Maps": ("Maps Application", .user),
        "Calendar": ("Calendar Application", .user),
        "Contacts": ("Contacts Application", .user),
        "Notes": ("Notes Application", .user),
        "Reminders": ("Reminders Application", .user),
        "Preview": ("Preview Application", .user),
        "TextEdit": ("Text Editor", .user),
        "Terminal": ("Terminal Application", .user),
        "Console": ("Console Application", .user),
        "Activity Monitor": ("Activity Monitor", .user),
        "System Settings": ("System Settings", .user),
        "System Preferences": ("System Preferences", .user),
        "App Store": ("App Store Application", .user),
        "Keynote": ("Keynote Presentation App", .user),
        "Pages": ("Pages Word Processor", .user),
        "Numbers": ("Numbers Spreadsheet App", .user),
        "Xcode": ("Xcode IDE", .user),
        "Microsoft Word": ("Microsoft Word", .user),
        "Microsoft Excel": ("Microsoft Excel", .user),
        "Microsoft PowerPoint": ("Microsoft PowerPoint", .user),
        "Microsoft Outlook": ("Microsoft Outlook", .user),
        "Slack": ("Slack Messaging", .user),
        "Slack Helper": ("Slack Helper Process", .user),
        "Discord": ("Discord Communication", .user),
        "Discord Helper": ("Discord Helper Process", .user),
        "Zoom": ("Zoom Video Conferencing", .user),
        "zoom.us": ("Zoom Video Conferencing", .user),
        "Microsoft Teams": ("Microsoft Teams", .user),
        "Spotify": ("Spotify Music", .user),
        "Spotify Helper": ("Spotify Helper Process", .user),
        "VLC": ("VLC Media Player", .user),
        "IINA": ("IINA Media Player", .user),
        "Telegram": ("Telegram Messaging", .user),
        "WhatsApp": ("WhatsApp Messaging", .user),
        "Notion": ("Notion Workspace", .user),
        "Notion Helper": ("Notion Helper Process", .user),
        "Obsidian": ("Obsidian Notes", .user),
        "Visual Studio Code": ("VS Code Editor", .user),
        "Code Helper": ("VS Code Helper Process", .user),
        "IntelliJ IDEA": ("IntelliJ IDEA IDE", .user),
        "PyCharm": ("PyCharm IDE", .user),
        "Sublime Text": ("Sublime Text Editor", .user),
        "Atom": ("Atom Editor", .user),
        "iTerm2": ("iTerm2 Terminal", .user),
        "Alacritty": ("Alacritty Terminal", .user),
        "Docker": ("Docker Desktop", .user),
        "Docker Desktop": ("Docker Desktop", .user),
        "Postman": ("Postman API Client", .user),
        "Figma": ("Figma Design Tool", .user),
        "Adobe Photoshop": ("Adobe Photoshop", .user),
        "Adobe Illustrator": ("Adobe Illustrator", .user),
        "Adobe Premiere Pro": ("Adobe Premiere Pro", .user),
        "Final Cut Pro": ("Final Cut Pro", .user),
        "1Password": ("1Password Password Manager", .user),
        "Dropbox": ("Dropbox Cloud Storage", .user),
        "Google Drive": ("Google Drive Cloud Storage", .user),
        "OneDrive": ("Microsoft OneDrive", .user),
        "Alfred": ("Alfred Productivity App", .user),
        "Raycast": ("Raycast Launcher", .user),
        "Rectangle": ("Rectangle Window Manager", .user),
        "Magnet": ("Magnet Window Manager", .user),
        "Bartender": ("Bartender Menu Bar Manager", .user),
        "CleanMyMac X": ("CleanMyMac Utility", .user),
        "MonitorControl": ("Monitor Control Utility", .user),
        "The Unarchiver": ("The Unarchiver", .user),
        "Transmission": ("Transmission BitTorrent", .user),

        // Development Tools
        "node": ("Node.js Runtime", .user),
        "npm": ("Node Package Manager", .user),
        "yarn": ("Yarn Package Manager", .user),
        "pnpm": ("PNPM Package Manager", .user),
        "bun": ("Bun JavaScript Runtime", .user),
        "deno": ("Deno Runtime", .user),
        "python3": ("Python 3 Interpreter", .user),
        "python": ("Python Interpreter", .user),
        "python2": ("Python 2 Interpreter", .user),
        "ruby": ("Ruby Interpreter", .user),
        "java": ("Java Runtime", .user),
        "javac": ("Java Compiler", .user),
        "cargo": ("Rust Package Manager", .user),
        "rustc": ("Rust Compiler", .user),
        "go": ("Go Programming Language", .user),
        "gcc": ("GNU C Compiler", .user),
        "clang": ("LLVM C Compiler", .user),
        "swift": ("Swift Compiler", .user),
        "swiftc": ("Swift Compiler", .user),
        "php": ("PHP Interpreter", .user),
        "perl": ("Perl Interpreter", .user),

        // Databases
        "postgres": ("PostgreSQL Database", .user),
        "postgresql": ("PostgreSQL Database", .user),
        "mysqld": ("MySQL Database Server", .user),
        "mysql": ("MySQL Client", .user),
        "redis-server": ("Redis Cache Server", .user),
        "redis-cli": ("Redis Client", .user),
        "mongod": ("MongoDB Database", .user),
        "mongo": ("MongoDB Client", .user),
        "memcached": ("Memcached Server", .user),
        "sqlite3": ("SQLite Database", .user),
        "mariadb": ("MariaDB Database", .user),

        // Web Servers
        "nginx": ("Nginx Web Server", .user),
        "httpd": ("Apache HTTP Server", .user),
        "apache2": ("Apache HTTP Server", .user),

        // Docker & Containers
        "com.docker.backend": ("Docker Backend", .user),
        "com.docker.supervisor": ("Docker Supervisor", .user),
        "com.docker.cli": ("Docker CLI", .user),
        "dockerd": ("Docker Daemon", .user),
        "containerd": ("Container Runtime", .user),
        "docker-compose": ("Docker Compose", .user),
        "kubectl": ("Kubernetes CLI", .user),
        "podman": ("Podman Container Tool", .user),

        // Build Tools
        "webpack": ("Webpack Bundler", .user),
        "vite": ("Vite Build Tool", .user),
        "rollup": ("Rollup Bundler", .user),
        "esbuild": ("ESBuild Bundler", .user),
        "parcel": ("Parcel Bundler", .user),
        "tsc": ("TypeScript Compiler", .user),
        "eslint": ("ESLint Linter", .user),
        "prettier": ("Prettier Code Formatter", .user),
        "jest": ("Jest Test Runner", .user),
        "vitest": ("Vitest Test Runner", .user),
        "mocha": ("Mocha Test Runner", .user),
        "jasmine": ("Jasmine Test Runner", .user),
        "karma": ("Karma Test Runner", .user),
        "babel": ("Babel JavaScript Compiler", .user),
        "make": ("GNU Make Build Tool", .user),
        "cmake": ("CMake Build System", .user),
        "gradle": ("Gradle Build Tool", .user),
        "maven": ("Maven Build Tool", .user),
        "ant": ("Apache Ant Build Tool", .user),

        // Version Control
        "git": ("Git Version Control", .user),
        "git-credential-osxkeychain": ("Git Credential Helper", .user),
        "gh": ("GitHub CLI", .user),
        "hub": ("GitHub Hub CLI", .user),
        "svn": ("Subversion Version Control", .user),
        "hg": ("Mercurial Version Control", .user),

        // Package Managers & Tools
        "brew": ("Homebrew Package Manager", .user),
        "pip": ("Python Package Installer", .user),
        "pip3": ("Python 3 Package Installer", .user),
        "gem": ("Ruby Package Manager", .user),
        "bundler": ("Ruby Bundler", .user),
        "composer": ("PHP Composer", .user),
        "conda": ("Conda Package Manager", .user),

        // Shell & Terminal Tools
        "tcsh": ("TCSH Shell", .user),
        "ksh": ("Korn Shell", .user),
        "vim": ("Vim Text Editor", .user),
        "nvim": ("Neovim Editor", .user),
        "emacs": ("Emacs Editor", .user),
        "nano": ("Nano Editor", .user),
        "tmux": ("Terminal Multiplexer", .user),
        "screen": ("GNU Screen", .user),
    ]

    static func lookup(_ processName: String) -> (String, ProcessOrigin)? {
        dictionary[processName]
    }

    static func lookup(_ processName: String, defaultDescription: String = "Unknown") -> (String, ProcessOrigin) {
        if let entry = dictionary[processName] {
            return entry
        }
        return (defaultDescription, .unknown)
    }

    // MARK: - Smart Lookup (multi-layer identification)

    /// Cache for heuristic/path results (dictionary hits skip the cache).
    /// `NSCache` is internally thread-safe, so sharing it across isolation domains is sound.
    nonisolated(unsafe) private static let lookupCache = NSCache<NSString, LookupBox>()

    private final class LookupBox: NSObject {
        let processDescription: String
        let origin: ProcessOrigin
        init(_ processDescription: String, _ origin: ProcessOrigin) {
            self.processDescription = processDescription
            self.origin = origin
        }
    }

    /// Multi-layer process identification (dictionary → NSWorkspace → path → heuristics).
    /// `nsAppName` should be pre-resolved from NSWorkspace on the main thread before calling this.
    /// Origin is a heuristic ownership signal, not a termination-safety guarantee.
    static func smartLookup(name: String, path: String, nsAppName: String?) -> (String, ProcessOrigin) {
        // 1. Static dictionary — exact match (fast path, no cache needed)
        if let entry = dictionary[name] {
            return entry
        }

        // 2. NSWorkspace — identifies GUI applications by PID
        if let appName = nsAppName {
            return (plainEnglishAppDescription(appName: appName, processName: name), .user)
        }

        let cacheKey = "\(name)|\(path)" as NSString
        if let cached = lookupCache.object(forKey: cacheKey) {
            return (cached.processDescription, cached.origin)
        }

        let result: (String, ProcessOrigin)
        if let bundleResult = appBundleLookup(name: name, path: path) {
            result = bundleResult
        } else if let pathResult = pathBasedLookup(name: name, path: path) {
            result = pathResult
        } else if let patternResult = patternBasedLookup(name: name) {
            result = patternResult
        } else {
            result = (fallbackDescription(name: name), .unknown)
        }

        lookupCache.setObject(LookupBox(result.0, result.1), forKey: cacheKey)
        return result
    }

    // MARK: - Layer 3: App bundle extraction

    private static func appBundleLookup(name: String, path: String) -> (String, ProcessOrigin)? {
        guard !path.isEmpty else { return nil }

        // Find the outermost .app bundle in the path
        // e.g. /Applications/Slack.app/Contents/Frameworks/Slack Helper.app/Contents/MacOS/Slack Helper
        //   → parent app = "Slack"
        guard let appRange = path.range(of: ".app/", options: .literal) ?? path.range(of: ".app", options: [.literal, .backwards]) else {
            return nil
        }

        let beforeApp = path[path.startIndex..<appRange.lowerBound]
        let appName = String(beforeApp.split(separator: "/").last ?? "")

        guard appName.count > 3, appName.localizedCaseInsensitiveCompare("com") != .orderedSame else { return nil }

        // Determine if this process IS the app or a helper/subprocess of it
        let isHelper = name != appName
        let classifiedOrigin: ProcessOrigin = path.hasPrefix("/Applications") || path.contains("/Users/") ? .user : .system

        if isHelper {
            return ("\(appName) (\(humanizeProcessRole(name)))", classifiedOrigin)
        } else {
            return (plainEnglishAppDescription(appName: appName, processName: name), classifiedOrigin)
        }
    }

    // MARK: - Layer 4: Path-based categorization

    private static func pathBasedLookup(name: String, path: String) -> (String, ProcessOrigin)? {
        guard !path.isEmpty else { return nil }

        // Apple system paths
        let systemPrefixes = [
            "/System/Library/",
            "/usr/libexec/",
            "/usr/sbin/",
            "/usr/bin/",
            "/Library/Apple/",
            "/System/iOSSupport/",
            "/System/Volumes/",
        ]

        for prefix in systemPrefixes {
            if path.hasPrefix(prefix) {
                return (describeSystemPath(name: name, path: path), .system)
            }
        }

        // Apple frameworks in /Library
        if path.hasPrefix("/Library/") && !path.hasPrefix("/Library/Application Support/") {
            return (describeSystemPath(name: name, path: path), .system)
        }

        // User application paths
        if path.hasPrefix("/Applications/") {
            return (fallbackDescription(name: name), .user)
        }

        // User home directory paths
        if path.contains("/Users/") {
            return (fallbackDescription(name: name), .user)
        }

        // Homebrew / developer tools
        if path.hasPrefix("/opt/homebrew/") || path.hasPrefix("/usr/local/") {
            return ("\(name) (Developer Tool)", .user)
        }

        return nil
    }

    // MARK: - Layer 5: Name pattern heuristics

    private static func patternBasedLookup(name: String) -> (String, ProcessOrigin)? {
        // com.apple.* prefix — definitely Apple system
        if name.hasPrefix("com.apple.") {
            let shortName = String(name.dropFirst("com.apple.".count))
            return ("Apple \(humanizeDotNotation(shortName))", .system)
        }

        // com.* prefix (third-party reverse domain notation)
        if name.hasPrefix("com.") && !name.hasPrefix("com.apple.") {
            let components = name.components(separatedBy: ".")
            if components.count >= 3 {
                let appName = components[2].capitalized
                return (appName, .user)
            }
        }

        // io.*, dev.*, app.*, org.* prefixes (common for modern apps)
        for prefix in ["io.", "dev.", "app.", "org."] {
            if name.hasPrefix(prefix) {
                let components = name.components(separatedBy: ".")
                if components.count >= 2 {
                    let appName = components[1].capitalized
                    return (appName, .user)
                }
            }
        }

        // Node.js processes (node with arguments becomes the script name)
        if name.contains("node") && !name.hasPrefix("node") {
            return ("Node.js (\(name))", .user)
        }

        // Weak name heuristics alone are not enough to claim System origin.
        // Leave Agent/Helper/Service/XPC/*d patterns as Unknown unless a stronger
        // path or dictionary signal classified them above.

        // Language runtime patterns
        if name.hasPrefix("python") || name.hasSuffix(".py") {
            return ("Python Script", .user)
        }
        if name.hasPrefix("ruby") || name.hasSuffix(".rb") {
            return ("Ruby Script", .user)
        }
        if name.hasSuffix(".sh") || name == "sh" {
            return ("Shell Script", .user)
        }
        if name.hasSuffix(".js") {
            return ("JavaScript Script", .user)
        }
        if name.hasSuffix(".ts") {
            return ("TypeScript Script", .user)
        }

        return nil
    }

    // MARK: - Helpers

    private static func humanizeProcessRole(_ name: String) -> String {
        if name.contains("Helper") || name.contains("helper") { return "Helper" }
        if name.contains("Renderer") || name.contains("renderer") { return "Renderer" }
        if name.contains("GPU") || name.contains("gpu") { return "GPU Process" }
        if name.contains("Plugin") || name.contains("plugin") { return "Plugin" }
        if name.contains("Worker") || name.contains("worker") { return "Worker" }
        if name.contains("Utility") || name.contains("utility") { return "Utility" }
        if name.contains("Network") || name.contains("network") { return "Network" }
        if name.contains("Crash") { return "Crash Handler" }
        return "Background Process"
    }

    private static func humanizeDotNotation(_ name: String) -> String {
        // "WebKit.Networking" → "WebKit Networking"
        name.replacingOccurrences(of: ".", with: " ")
    }

    /// Avoid repeating the raw process name as its own description.
    private static func plainEnglishAppDescription(appName: String, processName: String) -> String {
        let trimmed = appName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return processName }
        if trimmed.localizedCaseInsensitiveCompare(processName) == .orderedSame {
            if trimmed.localizedCaseInsensitiveContains("helper") {
                return "\(trimmed) Process"
            }
            return "\(trimmed) Application"
        }
        return trimmed
    }

    private static func fallbackDescription(name: String) -> String {
        if name.localizedCaseInsensitiveContains("helper") {
            return "\(name) Process"
        }
        let lowered = name.lowercased()
        if lowered.hasSuffix("daemon") || lowered.hasSuffix("service") || lowered.hasSuffix("agent") {
            return "\(name) (Background Process)"
        }
        if name.hasSuffix("d"), name.count > 3, name == lowered {
            return "\(name) (Background Process)"
        }
        if name.contains(".") {
            return humanizeDotNotation(name)
        }
        return "\(name) Application"
    }

    private static func describeSystemPath(name: String, path: String) -> String {
        // Provide context from the system path
        if path.contains("/PrivateFrameworks/") {
            return "\(name) (System Framework)"
        }
        if path.contains("/Frameworks/") {
            return "\(name) (Framework Service)"
        }
        if path.contains("/CoreServices/") {
            return "\(name) (Core Service)"
        }
        if path.contains("/PreferencePanes/") {
            return "\(name) (Preference Pane)"
        }
        if path.hasPrefix("/usr/libexec/") {
            return "\(name) (System Service)"
        }
        if path.hasPrefix("/usr/sbin/") {
            return "\(name) (System Admin)"
        }
        if path.hasPrefix("/usr/bin/") {
            return "\(name) (System Utility)"
        }
        return "\(name) (macOS)"
    }
}
