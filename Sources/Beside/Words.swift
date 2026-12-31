// SPDX-License-Identifier: MIT OR Apache-2.0

/// Every word of the window, in English and French.
public struct Words: Equatable, Sendable {
    public let title: String
    public let text: String
    /// Numbered steps, only where the person has to do something outside of the app.
    public var steps: [String] = []
    public var button: String?
    /// A second way, only if there is one.
    public var other: String?
    /// What is said below, in small letters, before anything happens.
    public var note: String?

    public init(for screen: Screen, french: Bool) {
        self = french ? Words.french(screen) : Words.english(screen)
    }

    private init(
        _ title: String, _ text: String, steps: [String] = [], button: String? = nil,
        other: String? = nil, note: String? = nil
    ) {
        (self.title, self.text, self.steps) = (title, text, steps)
        (self.button, self.other, self.note) = (button, other, note)
    }

    private static func english(_ screen: Screen) -> Words {
        switch screen {
        case .welcome(let space):
            Words(
                "Beonux, on your Mac.", "It moves in beside macOS.\nEverything you have stays where it is.",
                button: "Get Beonux",
                note:
                    "Uses \(space.beonux / Space.gigabyte) GB of your free space. Remove it here, whenever you like.\n"
                    + "Beonux is new, so have a backup.")
        case .working:
            Words("Beonux is moving in.", "Carry on with your work. This takes care of itself.")
        case .allow:
            Words(
                "One thing only you can do.",
                "Your Mac asks its owner before it starts another system.\nTake a picture of this with your phone.",
                steps: [
                    "Choose your name and type your password.",
                    "In the menu Utilities, open Startup Security Utility.",
                    "Choose No Security, then restart.",
                ],
                button: "Restart my Mac",
                note: "This lowers a protection of your Mac. Full Security, in the same place, raises it again.\n"
                    + "Beonux does not start while it is on.")
        case .ready:
            Words("Beonux is ready.", "Your Mac restarts into it. macOS is one restart away.", button: "Start Beonux")
        case .here:
            Words(
                "Beonux is on this Mac.", "macOS and Beonux live side by side.", button: "Start Beonux",
                other: "Remove Beonux",
                note: "Removing erases everything saved in Beonux.\nmacOS gets all of its space back.")
        case .stopped(let reason): english(reason)
        }
    }

    private static func english(_ reason: Screen.Reason) -> Words {
        switch reason {
        case .appleProcessor:
            Words("Not for this Mac yet.", "Beonux needs a Mac with an Intel processor.\nNothing was changed.")
        case .tooLittle(let gigabytes):
            Words(
                "A little more room.",
                "Free \(gigabytes) GB on this Mac, and Beonux goes on by itself.\nNothing was changed.")
        case .battery:
            Words("Plug in your Mac.", "Beonux starts moving in as soon as there is power.\nNothing was changed.")
        case .unknownDisk:
            Words(
                "This disk is unusual.", "It is divided in a way that Beonux does not know.\nEverything was left alone."
            )
        }
    }

    private static func french(_ screen: Screen) -> Words {
        switch screen {
        case .welcome(let space):
            Words(
                "Beonux, sur votre Mac.", "Il s’installe à côté de macOS.\nTout ce que vous avez reste à sa place.",
                button: "Obtenir Beonux",
                note:
                    "Utilise \(space.beonux / Space.gigabyte) Go de votre espace libre. Retirez-le ici, quand vous voulez.\n"
                    + "Beonux est récent : faites une sauvegarde.")
        case .working:
            Words("Beonux s’installe.", "Continuez votre travail. Tout se fait tout seul.")
        case .allow:
            Words(
                "À vous de jouer, une seule fois.",
                "Votre Mac exige votre accord pour démarrer un autre système.\nPrenez ceci en photo avec votre téléphone.",
                steps: [
                    "Choisissez votre nom et saisissez votre mot de passe.",
                    "Menu Utilitaires : ouvrez Utilitaire Sécurité au démarrage.",
                    "Choisissez Aucune sécurité, puis redémarrez.",
                ],
                button: "Redémarrer mon Mac",
                note: "Cela abaisse une protection du Mac. Au même endroit, Sécurité maximale la rétablit.\n"
                    + "Beonux ne démarre pas tant qu’elle est active.")
        case .ready:
            Words(
                "Beonux est prêt.", "Votre Mac redémarre dessus. macOS reste à un redémarrage.",
                button: "Démarrer Beonux")
        case .here:
            Words(
                "Beonux est sur ce Mac.", "macOS et Beonux vivent côte à côte.", button: "Démarrer Beonux",
                other: "Retirer Beonux",
                note: "Le retrait efface tout ce qui est enregistré dans Beonux.\nmacOS récupère tout son espace.")
        case .stopped(let reason): french(reason)
        }
    }

    private static func french(_ reason: Screen.Reason) -> Words {
        switch reason {
        case .appleProcessor:
            Words("Pas encore pour ce Mac.", "Beonux a besoin d’un Mac à processeur Intel.\nRien n’a été modifié.")
        case .tooLittle(let gigabytes):
            Words(
                "Un peu plus de place.",
                "Libérez \(gigabytes) Go sur ce Mac : Beonux continuera tout seul.\nRien n’a été modifié.")
        case .battery:
            Words("Branchez votre Mac.", "Beonux s’installe dès qu’il y a du courant.\nRien n’a été modifié.")
        case .unknownDisk:
            Words(
                "Ce disque est inhabituel.",
                "Il est divisé d’une façon que Beonux ne connaît pas.\nTout a été laissé en l’état.")
        }
    }
}
