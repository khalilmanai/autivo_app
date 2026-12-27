///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsFr with BaseTranslations<AppLocale, Translations> implements Translations {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsFr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.fr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <fr>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key);

	late final TranslationsFr _root = this; // ignore: unused_field

	@override 
	TranslationsFr $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsFr(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$auth$fr auth = _Translations$auth$fr._(_root);
	@override late final _Translations$catalog$fr catalog = _Translations$catalog$fr._(_root);
	@override late final _Translations$common$fr common = _Translations$common$fr._(_root);
	@override late final _Translations$errors$fr errors = _Translations$errors$fr._(_root);
	@override late final _Translations$garage$fr garage = _Translations$garage$fr._(_root);
	@override late final _Translations$marketplace$fr marketplace = _Translations$marketplace$fr._(_root);
	@override late final _Translations$parts$fr parts = _Translations$parts$fr._(_root);
	@override late final _Translations$profile$fr profile = _Translations$profile$fr._(_root);
	@override late final _Translations$services$fr services = _Translations$services$fr._(_root);
	@override late final _Translations$validation$fr validation = _Translations$validation$fr._(_root);
}

// Path: auth
class _Translations$auth$fr implements Translations$auth$en {
	_Translations$auth$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get login => 'Connexion';
	@override String get register => 'Inscription';
	@override String get email => 'E-mail';
	@override String get password => 'Mot de passe';
	@override String get confirmPassword => 'Confirmer le mot de passe';
	@override String get firstName => 'Prénom';
	@override String get lastName => 'Nom';
	@override String get forgotPassword => 'Mot de passe oublié ?';
	@override String get resetPassword => 'Réinitialiser le mot de passe';
	@override String get newPassword => 'Nouveau mot de passe';
	@override String get currentPassword => 'Mot de passe actuel';
	@override String get dontHaveAccount => 'Pas de compte ?';
	@override String get alreadyHaveAccount => 'Déjà un compte ?';
	@override String get signUp => 'S\'inscrire';
	@override String get signIn => 'Se connecter';
	@override String get signingIn => 'Connexion en cours...';
	@override String get welcomeBack => 'Bon retour';
	@override String get signInSubtitle => 'Connectez-vous pour gérer vos véhicules, entretiens et diagnostics.';
	@override String get useAnotherAccount => 'Changer de compte';
	@override String get sendResetLink => 'Envoyer le lien de réinitialisation';
	@override String get resetPasswordTitle => 'Réinitialiser votre mot de passe';
	@override String get resetPasswordSubtitle => 'Entrez votre nouveau mot de passe ci-dessous';
	@override String get forgotPasswordSubtitle => 'Entrez votre email et nous vous enverrons un lien de réinitialisation';
	@override String get orContinueWith => 'Ou continuez avec';
	@override String get google => 'Google';
	@override String get googleSignInDisabled => 'La connexion Google n\'est pas configurée';
}

// Path: catalog
class _Translations$catalog$fr implements Translations$catalog$en {
	_Translations$catalog$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get catalog => 'Catalogue';
	@override String get vehicleCatalog => 'Catalogue véhicules';
	@override String get makes => 'Marques';
	@override String get models => 'Modèles';
	@override String get specifications => 'Spécifications';
	@override String get engines => 'Moteurs';
	@override String get transmissions => 'Transmissions';
	@override String get searchMakes => 'Rechercher des marques...';
	@override String get searchModels => 'Rechercher des modèles...';
	@override String get selectMake => 'Sélectionner une marque';
	@override String get selectModel => 'Sélectionner un modèle';
	@override String get selectYear => 'Sélectionner une année';
	@override String get fuel => 'Carburant';
	@override String get bodyClass => 'Carrosserie';
	@override String get engine => 'Moteur';
	@override String get drivetrain => 'Transmission';
	@override String get frontWheelDrive => 'Traction avant';
	@override String get rearWheelDrive => 'Propulsion arrière';
	@override String get allWheelDrive => 'Transmission intégrale';
	@override String get fourWheelDrive => 'Quatre roues motrices';
	@override String get twoWheelDrive => 'Deux roues motrices';
	@override String get noMakesFound => 'Aucune marque trouvée';
	@override String get noModelsFound => 'Aucun modèle trouvé';
	@override String get noResults => 'Aucun résultat';
	@override String get nothingMatches => 'Aucun résultat pour votre recherche.';
	@override String get clearSearch => 'Effacer la recherche';
	@override String get configurations => 'Configurations';
	@override String get selectVehicle => 'Sélectionner un véhicule';
	@override String get selectModelFirst => 'Sélectionnez d\'abord un modèle';
	@override String get useThisVehicle => 'Utiliser ce véhicule';
	@override String get startOver => 'Recommencer';
	@override String get yearLabel => 'Année :';
	@override String get gearsUnit => 'rapports';
	@override String get noYearsForModel => 'Aucune donnée pour ce modèle pour le moment';
	@override String get noConfigurations => 'Aucune configuration trouvée';
	@override String get noEngines => 'Aucun moteur trouvé';
	@override String get noTransmissions => 'Aucune boîte trouvée';
}

// Path: common
class _Translations$common$fr implements Translations$common$en {
	_Translations$common$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get appTitle => 'Autivo';
	@override String get loading => 'Chargement...';
	@override String get error => 'Erreur';
	@override String get success => 'Succès';
	@override String get retry => 'Réessayer';
	@override String get close => 'Fermer';
	@override String get confirm => 'Confirmer';
	@override String get back => 'Retour';
	@override String get next => 'Suivant';
	@override String get done => 'Terminé';
	@override String get skip => 'Ignorer';
	@override String get search => 'Rechercher';
	@override String get filter => 'Filtrer';
	@override String get sort => 'Trier';
	@override String get all => 'Tous';
	@override String get save => 'Enregistrer';
	@override String get cancel => 'Annuler';
	@override String get delete => 'Supprimer';
	@override String get edit => 'Modifier';
	@override String get update => 'Mettre à jour';
	@override String get create => 'Créer';
	@override String get status => 'Statut';
	@override String get health => 'Santé';
	@override String get specs => 'Spécifications';
	@override String get dueSoon => 'Bientôt dû';
	@override String get uploadPhoto => 'Téléverser une photo';
	@override String get removePhoto => 'Supprimer la photo';
	@override String get connected => 'Connecté';
	@override String get offline => 'Hors ligne';
	@override String get active => 'Actif';
	@override String get maintenance => 'Maintenance requise';
	@override String get inactive => 'Inactif';
	@override String get notes => 'Notes';
	@override String get date => 'Date';
	@override String get title => 'Titre';
	@override String get cost => 'Coût';
	@override String get category => 'Catégorie';
	@override String get engine => 'Moteur';
	@override String get transmission => 'Transmission';
	@override String get mileage => 'Kilométrage';
	@override String get color => 'Couleur';
	@override String get colorName => 'Nom de la couleur';
	@override String get year => 'Année';
	@override String get overview => 'Aperçu';
	@override String get details => 'Détails';
	@override String get add => 'Ajouter';
	@override String get summary => 'Résumé';
	@override String get schedule => 'Planification';
	@override String get somethingWentWrong => 'Une erreur est survenue';
	@override String get couldNotLoadRecord => 'Impossible de charger cet enregistrement. Vérifiez votre connexion et réessayez.';
	@override String get selectDate => 'Choisir une date';
	@override String get required => 'Ce champ est obligatoire';
	@override String get invalidNumber => 'Saisissez un nombre valide';
	@override String get mustBePositive => 'Doit être supérieur à zéro';
	@override String get updated => 'Mis à jour';
	@override String get basicInformation => 'Informations de base';
	@override String get technicalDetails => 'Détails techniques';
	@override String get vinRegistration => 'VIN et immatriculation';
	@override String get systemMetadata => 'Métadonnées système';
	@override String get method => 'Méthode';
	@override String get created => 'Créé le';
	@override String get lastUpdated => 'Dernière mise à jour';
	@override String get colorCode => 'Code couleur';
	@override String get addVehiclePhoto => 'Ajouter une photo du véhicule';
	@override String get deleteCarConfirm => 'Supprimer {name} ? Cette action est irréversible.';
	@override String get notAvailable => 'N/D';
}

// Path: errors
class _Translations$errors$fr implements Translations$errors$en {
	_Translations$errors$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get invalidCredentials => 'E-mail ou mot de passe incorrect. Vérifiez vos identifiants et réessayez.';
	@override String get emailAlreadyExists => 'Un compte existe déjà avec cet e-mail. Essayez de vous connecter ou de réinitialiser votre mot de passe.';
	@override String get userNotFound => 'Aucun compte ne correspond à cette adresse e-mail.';
	@override String get accountInactive => 'Votre compte est actuellement inactif. Contactez le support pour obtenir de l\'aide.';
	@override String get rateLimitExceeded => 'Trop de tentatives en peu de temps. Veuillez patienter un instant avant de réessayer.';
	@override String get validationError => 'Certains champs nécessitent votre attention. Vérifiez les détails ci-dessous.';
	@override String get networkError => 'Impossible de joindre les serveurs Autivo. Vérifiez votre Wi-Fi ou vos données mobiles et réessayez.';
	@override String get internetRequired => 'Une connexion Internet est nécessaire pour cette action. Connectez-vous puis réessayez.';
	@override String get timeout => 'La requête a expiré. Vérifiez votre connexion et réessayez.';
	@override String get unknownError => 'Une erreur inattendue s\'est produite. Veuillez réessayer.';
	@override String get sessionExpired => 'Votre session a expiré pour votre sécurité. Veuillez vous reconnecter.';
	@override String get invalidPassword => 'Le mot de passe saisi est incorrect. Veuillez le vérifier et réessayer.';
	@override String get invalidResetToken => 'Ce lien de réinitialisation est invalide ou a expiré. Veuillez en demander un nouveau.';
	@override String get carNotFound => 'Ce véhicule est introuvable. Il a peut-être été supprimé de votre garage.';
	@override String get maintenanceNotFound => 'Cet enregistrement d\'entretien est introuvable. Il a peut-être été supprimé.';
	@override String get vinAlreadyExistsInGarage => 'Un véhicule avec ce VIN existe déjà dans votre garage.';
	@override String get invalidVinFormat => 'Le numéro VIN doit contenir 17 caractères (lettres et chiffres, sans I, O ni Q).';
	@override String get vinDecodeFailed => 'Impossible de décoder ce VIN. Vérifiez les 17 caractères et réessayez.';
	@override String get licensePlateAlreadyExists => 'Un véhicule avec cette plaque tunisienne existe déjà.';
	@override String get accessDenied => 'Vous n\'avez pas l\'autorisation d\'effectuer cette action.';
	@override String get notFound => 'L\'élément demandé est introuvable.';
	@override String get conflict => 'Cette action entre en conflit avec des données existantes. Actualisez et réessayez.';
	@override String get missingParameter => 'Des informations obligatoires sont manquantes. Veuillez remplir tous les champs requis.';
	@override String get malformedJson => 'Le format des données envoyées est invalide. Veuillez réessayer.';
	@override String get internalServerError => 'Nos serveurs ont rencontré une erreur interne. Réessayez dans quelques instants.';
	@override String get serverUnavailable => 'Le service est temporairement indisponible. Patientez un instant et réessayez.';
	@override String get titleAuthError => 'Problème de connexion';
	@override String get titleNetworkError => 'Problème réseau';
	@override String get titleValidationError => 'Vérifiez votre saisie';
	@override String get titleServerError => 'Service indisponible';
	@override String get titleNotFound => 'Introuvable';
	@override String get titleGenericError => 'Une erreur est survenue';
	@override String get hintResetPassword => 'Mot de passe oublié ? Vous pouvez le réinitialiser ci-dessous.';
	@override String get hintCheckConnection => 'Vérifiez votre connexion Internet puis appuyez sur Réessayer.';
}

// Path: garage
class _Translations$garage$fr implements Translations$garage$en {
	_Translations$garage$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get garage => 'Garage';
	@override String get addVehicle => 'Ajouter un véhicule';
	@override String get addCar => 'Ajouter une voiture';
	@override String get noVehicles => 'Aucun véhicule pour l\'instant';
	@override String get noVehiclesSubtitle => 'Ajoutez votre première voiture pour commencer';
	@override String get scanVin => 'Scanner le VIN';
	@override String get manualEntry => 'Saisie manuelle';
	@override String get vinDecode => 'Décodage VIN';
	@override String get decode => 'Décoder';
	@override String get make => 'Marque';
	@override String get model => 'Modèle';
	@override String get fuelType => 'Type de carburant';
	@override String get vin => 'VIN';
	@override String get licensePlate => 'Plaque d\'immatriculation';
	@override String get serviceInterval => 'Intervalle de service (km)';
	@override String get healthScore => 'Score de santé';
	@override String get excellent => 'Excellent';
	@override String get good => 'Bon';
	@override String get fair => 'Moyen';
	@override String get poor => 'Mauvais';
	@override String get upcomingMaintenance => 'Entretiens à venir';
	@override String get dashboardSubtitle => 'Tout pour vos véhicules au même endroit';
	@override String get sectionVehicles => 'Mes véhicules';
	@override String get vehicles => 'Véhicules';
	@override String get active => 'Actives';
	@override String get inMaintenance => 'En maintenance';
	@override String get scanOrEnterVin => 'Scanner ou saisir le VIN';
	@override String get vinDecodeSubtitle => 'Saisissez un VIN de 17 caractères pour décoder les informations du véhicule';
	@override String get vinScanUnavailable => 'Le scan par caméra n\'est pas encore disponible. Saisissez le VIN manuellement.';
	@override String get vinHint => 'VIN à 17 caractères';
	@override String get colorNameHint => 'Bleu nuit';
	@override String get decodedResult => 'Résultat du décodage';
	@override String get addToGarage => 'Ajouter au garage';
	@override String get trim => 'Finition';
	@override String get source => 'Source';
	@override String get confidence => 'Confiance';
	@override String get bodyClass => 'Carrosserie';
	@override String get drivetrain => 'Transmission';
	@override String get missingFields => 'Manquant : {fields}';
	@override String get browseCatalog => 'Parcourir le catalogue';
	@override String get fromCatalog => 'Depuis le catalogue';
}

// Path: marketplace
class _Translations$marketplace$fr implements Translations$marketplace$en {
	_Translations$marketplace$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get marketplace => 'Marketplace';
	@override String get title => 'Marketplace automobile';
	@override String get subtitle => 'Achetez et vendez des véhicules en Tunisie';
	@override String get browse => 'Explorer';
	@override String get myListings => 'Mes annonces';
	@override String get messages => 'Messages';
	@override String get listYourCar => 'Déposer une annonce';
	@override String get searchHint => 'Rechercher ville, gouvernorat, description...';
	@override String get allGovernorates => 'Tous les gouvernorats';
	@override String get noListings => 'Aucune annonce';
	@override String get noListingsSubtitle => 'Soyez le premier à mettre un véhicule en vente';
	@override String get noMyListings => 'Vous n\'avez aucune annonce';
	@override String get selectCar => 'Sélectionnez votre véhicule';
	@override String get selectCarHint => 'Choisissez un véhicule de votre garage';
	@override String get askingPrice => 'Prix demandé (TND)';
	@override String get priceHint => 'ex. 18500';
	@override String get description => 'Description';
	@override String get descriptionHint => 'État, kilométrage, options, motif de vente...';
	@override String get locationDetails => 'Lieu';
	@override String get governorate => 'Gouvernorat';
	@override String get city => 'Ville';
	@override String get cityHint => 'ex. La Marsa';
	@override String get address => 'Adresse (facultatif)';
	@override String get addressHint => 'Rue ou repère';
	@override String get pickOnMap => 'Touchez la carte pour placer le point de rendez-vous';
	@override String get mapLocation => 'Lieu sur la carte';
	@override String get privacy => 'Ce que les acheteurs peuvent voir';
	@override String get showCarDetails => 'Afficher les détails du véhicule';
	@override String get showCarDetailsSub => 'Kilométrage, moteur, VIN, couleur et caractéristiques';
	@override String get showServiceHistory => 'Afficher l\'historique d\'entretien';
	@override String get showServiceHistorySub => 'Permettre aux acheteurs de consulter les entretiens';
	@override String get acceptOffers => 'Accepter les propositions de prix';
	@override String get acceptOffersSub => 'Les acheteurs peuvent proposer un prix';
	@override String get openForDiscussion => 'Ouvert à la discussion';
	@override String get openForDiscussionSub => 'Les acheteurs peuvent vous écrire';
	@override String get publishListing => 'Publier l\'annonce';
	@override String get updateListing => 'Enregistrer';
	@override String get editListing => 'Modifier l\'annonce';
	@override String get markSold => 'Marquer comme vendu';
	@override String get closeListing => 'Clôturer l\'annonce';
	@override String get deleteListing => 'Supprimer l\'annonce';
	@override String get active => 'Active';
	@override String get sold => 'Vendu';
	@override String get closed => 'Clôturée';
	@override String get offers => 'Propositions';
	@override String get offer => 'Proposition';
	@override String get makeOffer => 'Proposer un prix';
	@override String get yourOffer => 'Votre proposition';
	@override String get yourOfferPending => 'Votre proposition attend le vendeur';
	@override String get yourOfferAccepted => 'Votre proposition a été acceptée';
	@override String get yourOfferRejected => 'Votre proposition a été refusée';
	@override String get offerAmount => 'Prix proposé (TND)';
	@override String get offerMessage => 'Message au vendeur (facultatif)';
	@override String get offerMessageHint => 'ex. Je peux payer comptant cette semaine';
	@override String get submitOffer => 'Envoyer la proposition';
	@override String get offersDisabled => 'Ce vendeur n\'accepte pas les propositions';
	@override String get noOffers => 'Aucune proposition';
	@override String get accept => 'Accepter';
	@override String get reject => 'Refuser';
	@override String get accepted => 'Acceptée';
	@override String get rejected => 'Refusée';
	@override String get pending => 'En attente';
	@override String get seller => 'Vendeur';
	@override String get buyer => 'Acheteur';
	@override String get startDiscussion => 'Démarrer la discussion';
	@override String get openDiscussion => 'Ouvrir la discussion';
	@override String get discussionClosed => 'La discussion n\'est pas ouverte pour cette annonce';
	@override String get chat => 'Discussion';
	@override String get typeMessage => 'Écrivez un message...';
	@override String get send => 'Envoyer';
	@override String get noMessages => 'Aucun message. Dites bonjour !';
	@override String get live => 'En direct';
	@override String get connecting => 'Connexion...';
	@override String get reconnecting => 'Reconnexion...';
	@override String get sellerDetailsHidden => 'Le vendeur a choisi de masquer les détails du véhicule';
	@override String get serviceHistory => 'Historique d\'entretien';
	@override String get noServiceHistory => 'Aucun entretien enregistré';
	@override String get hiddenHistory => 'Historique d\'entretien privé';
	@override String get hiddenDetails => 'Détails du véhicule privés';
	@override String get contactSeller => 'Contacter le vendeur';
	@override String get viewChat => 'Ouvrir la discussion';
	@override String get selectCarFirst => 'Sélectionnez d\'abord un véhicule de votre garage';
	@override String get createCarFirst => 'Ajoutez un véhicule à votre garage pour le vendre ici';
	@override String get goToGarage => 'Aller au garage';
	@override String get priceLabel => 'Prix';
	@override String get locationLabel => 'Lieu';
	@override String get listedBy => 'Annonce publiée par';
	@override String get vehicleDetails => 'Détails du véhicule';
	@override String get negotiable => 'Propositions bienvenues';
	@override String get discussionOpen => 'Ouvert à la discussion';
	@override String get noConversations => 'Aucune discussion';
	@override String get noConversationsSubtitle => 'Proposez un prix sur une annonce pour commencer';
	@override String get confirmDelete => 'Supprimer cette annonce ainsi que ses propositions et messages ?';
	@override String get confirmMarkSold => 'Marquer ce véhicule comme vendu ?';
	@override String get locationRequired => 'Choisissez un gouvernorat, une ville et un point sur la carte';
	@override String get plateFormatHint => 'Format tunisien : 241 تونس 1234 (7 chiffres)';
}

// Path: parts
class _Translations$parts$fr implements Translations$parts$en {
	_Translations$parts$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get parts => 'Pièces';
	@override String get partStatus => 'Statut de la pièce';
	@override String get original => 'Origine';
	@override String get replaced => 'Remplacé';
	@override String get serviced => 'Entretien effectué';
	@override String get worn => 'Usé';
	@override String get damaged => 'Endommagé';
	@override String get replacedAt => 'Remplacé le';
	@override String get mileageAtReplacement => 'Kilométrage au remplacement';
	@override String get partStatusLegend => 'Légende des statuts de pièces';
	@override String get engineParts => 'Moteur et transmission';
	@override String get brakeParts => 'Freins';
	@override String get suspensionParts => 'Suspension';
	@override String get tireParts => 'Pneus';
	@override String get bodyParts => 'Carrosserie et extérieur';
	@override String get electricalParts => 'Électrique';
	@override String get vehicleHealthMap => 'Carte de santé du véhicule';
	@override String get tapZonesHint => 'Touchez une zone pour mettre à jour son statut';
	@override String get partCategories => 'Catégories de pièces';
	@override String get noPartsTracked => 'Aucune pièce suivie';
	@override String get noPartsTrackedSubtitle => 'Les pièces ajoutées apparaîtront ici, regroupées par système.';
	@override String get mileageAtMaintenance => 'Kilométrage lors de l\'entretien';
	@override String get conditionDetailsHint => 'Ajoutez des détails sur l\'état...';
}

// Path: profile
class _Translations$profile$fr implements Translations$profile$en {
	_Translations$profile$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get profile => 'Profil';
	@override String get settings => 'Paramètres';
	@override String get security => 'Sécurité';
	@override String get changeEmail => 'Changer l\'email';
	@override String get changePassword => 'Changer le mot de passe';
	@override String get logout => 'Déconnexion';
	@override String get language => 'Langue';
	@override String get distanceUnit => 'Unité de distance';
	@override String get currency => 'Devise';
	@override String get preferences => 'Préférences';
	@override String get avatar => 'Avatar';
	@override String get removeAvatar => 'Supprimer l\'avatar';
	@override String get selectImage => 'Sélectionner une image';
	@override String get camera => 'Appareil photo';
	@override String get gallery => 'Galerie';
	@override String get changeEmailTitle => 'Changer l\'adresse email';
	@override String get changePasswordTitle => 'Changer le mot de passe';
	@override String get newEmail => 'Nouvel email';
	@override String get emailChanged => 'Email modifié avec succès';
	@override String get passwordChanged => 'Mot de passe modifié avec succès. Veuillez vous reconnecter.';
	@override String get selectLanguage => 'Sélectionner la langue';
	@override String get selectDistanceUnit => 'Sélectionner l\'unité de distance';
	@override String get selectCurrency => 'Sélectionner la devise';
	@override String get kilometers => 'Kilomètres (km)';
	@override String get miles => 'Miles (mi)';
	@override String get tunisianDinar => 'Dinar tunisien (TND)';
	@override String get euro => 'Euro (EUR)';
	@override String get usDollar => 'Dollar US (USD)';
	@override String get english => 'Anglais';
	@override String get french => 'Français';
	@override String get arabic => 'Arabe';
	@override String get darkMode => 'Mode sombre';
	@override String get lightMode => 'Mode clair';
	@override String get theme => 'Thème';
	@override String get appearance => 'Apparence';
	@override String get themeWhite => 'Blanc';
	@override String get themeBlack => 'Noir';
	@override String get themeNightOwl => 'Couche-tard';
	@override String get about => 'À propos';
	@override String get version => 'Version';
	@override String get buildNumber => 'Compilation';
	@override String get privacyPolicy => 'Politique de confidentialité';
	@override String get termsOfService => 'Conditions d\'utilisation';
	@override String get contactSupport => 'Contacter le support';
	@override String get appDescription => 'Gestion intelligente de véhicule et suivi d\'entretien';
	@override String get welcome => 'Bienvenue sur Autivo';
	@override String get welcomeSubtitle => 'Votre compagnon véhicule intelligent';
	@override String get onboardingGarageTitle => 'Votre voiture, tout au même endroit';
	@override String get onboardingGarageSubtitle => 'Retrouvez facilement toutes les informations de votre véhicule.';
	@override String get onboardingMaintenanceTitle => 'Anticipez l\'entretien';
	@override String get onboardingMaintenanceSubtitle => 'Suivez vos entretiens et sachez ce qui nécessite votre attention.';
	@override String get onboardingHealthTitle => 'Gardez un œil sur votre voiture';
	@override String get onboardingHealthSubtitle => 'Consultez l\'état de votre véhicule et prenez la route en confiance.';
	@override String get getStarted => 'Commencer';
}

// Path: services
class _Translations$services$fr implements Translations$services$en {
	_Translations$services$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get services => 'Services';
	@override String get maintenanceRecords => 'Historique d\'entretien';
	@override String get addMaintenance => 'Ajouter un entretien';
	@override String get maintenanceType => 'Type';
	@override String get nextServiceMileage => 'Prochain service (km)';
	@override String get nextServiceDue => 'Prochain service dû';
	@override String get nextServiceKm => 'Prochain service (km)';
	@override String get schedule => 'Planification';
	@override String get partsReplaced => 'Pièces remplacées';
	@override String get allPartsAdded => 'Toutes les pièces sont ajoutées';
	@override String get addPartsReplaced => 'Ajouter des pièces remplacées';
	@override String get recordNotFound => 'Enregistrement introuvable';
	@override String get overdue => 'En retard';
	@override String get allCaughtUp => 'Tout est à jour !';
	@override String get noUpcomingMaintenance => 'Aucun entretien à venir pour ce véhicule.';
	@override String get kmLeft => 'km restants';
}

// Path: validation
class _Translations$validation$fr implements Translations$validation$en {
	_Translations$validation$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get emailRequired => 'L\'email est obligatoire';
	@override String get emailInvalid => 'Veuillez saisir une adresse email valide';
	@override String get passwordRequired => 'Le mot de passe est obligatoire';
	@override String get passwordMinLength => 'Le mot de passe doit contenir au moins {min} caractères';
	@override String get passwordMaxLength => 'Le mot de passe doit contenir au maximum {max} caractères';
	@override String get passwordLowercase => 'Le mot de passe doit contenir une lettre minuscule';
	@override String get passwordUppercase => 'Le mot de passe doit contenir une lettre majuscule';
	@override String get passwordDigit => 'Le mot de passe doit contenir un chiffre';
	@override String get passwordSpecial => 'Le mot de passe doit contenir un caractère spécial';
	@override String get confirmPasswordRequired => 'Veuillez confirmer votre mot de passe';
	@override String get passwordsMismatch => 'Les mots de passe ne correspondent pas';
	@override String get fieldRequired => '{field} est obligatoire';
	@override String get fieldMinLength => '{field} doit contenir au moins {min} caractères';
	@override String get fieldMaxLength => '{field} doit contenir au maximum {max} caractères';
	@override String get vinInvalid => 'Le VIN doit comporter 17 caractères (lettres et chiffres, sans I, O, Q)';
	@override String get plateInvalid => 'Saisissez une plaque tunisienne : 241 تونس 1234 (3 chiffres, تونس, 4 chiffres)';
	@override String get mileageInvalid => 'Le kilométrage doit être un nombre positif ou nul';
	@override String get yearRequired => 'L\'année est obligatoire';
	@override String get yearRange => 'L\'année doit être comprise entre {min} et {max}';
	@override String get nonNegative => '{field} doit être un nombre positif ou nul';
	@override String get thisField => 'Ce champ';
	@override String get value => 'Valeur';
}

/// The flat map containing all translations for locale <fr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsFr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'auth.login' => 'Connexion',
			'auth.register' => 'Inscription',
			'auth.email' => 'E-mail',
			'auth.password' => 'Mot de passe',
			'auth.confirmPassword' => 'Confirmer le mot de passe',
			'auth.firstName' => 'Prénom',
			'auth.lastName' => 'Nom',
			'auth.forgotPassword' => 'Mot de passe oublié ?',
			'auth.resetPassword' => 'Réinitialiser le mot de passe',
			'auth.newPassword' => 'Nouveau mot de passe',
			'auth.currentPassword' => 'Mot de passe actuel',
			'auth.dontHaveAccount' => 'Pas de compte ?',
			'auth.alreadyHaveAccount' => 'Déjà un compte ?',
			'auth.signUp' => 'S\'inscrire',
			'auth.signIn' => 'Se connecter',
			'auth.signingIn' => 'Connexion en cours...',
			'auth.welcomeBack' => 'Bon retour',
			'auth.signInSubtitle' => 'Connectez-vous pour gérer vos véhicules, entretiens et diagnostics.',
			'auth.useAnotherAccount' => 'Changer de compte',
			'auth.sendResetLink' => 'Envoyer le lien de réinitialisation',
			'auth.resetPasswordTitle' => 'Réinitialiser votre mot de passe',
			'auth.resetPasswordSubtitle' => 'Entrez votre nouveau mot de passe ci-dessous',
			'auth.forgotPasswordSubtitle' => 'Entrez votre email et nous vous enverrons un lien de réinitialisation',
			'auth.orContinueWith' => 'Ou continuez avec',
			'auth.google' => 'Google',
			'auth.googleSignInDisabled' => 'La connexion Google n\'est pas configurée',
			'catalog.catalog' => 'Catalogue',
			'catalog.vehicleCatalog' => 'Catalogue véhicules',
			'catalog.makes' => 'Marques',
			'catalog.models' => 'Modèles',
			'catalog.specifications' => 'Spécifications',
			'catalog.engines' => 'Moteurs',
			'catalog.transmissions' => 'Transmissions',
			'catalog.searchMakes' => 'Rechercher des marques...',
			'catalog.searchModels' => 'Rechercher des modèles...',
			'catalog.selectMake' => 'Sélectionner une marque',
			'catalog.selectModel' => 'Sélectionner un modèle',
			'catalog.selectYear' => 'Sélectionner une année',
			'catalog.fuel' => 'Carburant',
			'catalog.bodyClass' => 'Carrosserie',
			'catalog.engine' => 'Moteur',
			'catalog.drivetrain' => 'Transmission',
			'catalog.frontWheelDrive' => 'Traction avant',
			'catalog.rearWheelDrive' => 'Propulsion arrière',
			'catalog.allWheelDrive' => 'Transmission intégrale',
			'catalog.fourWheelDrive' => 'Quatre roues motrices',
			'catalog.twoWheelDrive' => 'Deux roues motrices',
			'catalog.noMakesFound' => 'Aucune marque trouvée',
			'catalog.noModelsFound' => 'Aucun modèle trouvé',
			'catalog.noResults' => 'Aucun résultat',
			'catalog.nothingMatches' => 'Aucun résultat pour votre recherche.',
			'catalog.clearSearch' => 'Effacer la recherche',
			'catalog.configurations' => 'Configurations',
			'catalog.selectVehicle' => 'Sélectionner un véhicule',
			'catalog.selectModelFirst' => 'Sélectionnez d\'abord un modèle',
			'catalog.useThisVehicle' => 'Utiliser ce véhicule',
			'catalog.startOver' => 'Recommencer',
			'catalog.yearLabel' => 'Année :',
			'catalog.gearsUnit' => 'rapports',
			'catalog.noYearsForModel' => 'Aucune donnée pour ce modèle pour le moment',
			'catalog.noConfigurations' => 'Aucune configuration trouvée',
			'catalog.noEngines' => 'Aucun moteur trouvé',
			'catalog.noTransmissions' => 'Aucune boîte trouvée',
			'common.appTitle' => 'Autivo',
			'common.loading' => 'Chargement...',
			'common.error' => 'Erreur',
			'common.success' => 'Succès',
			'common.retry' => 'Réessayer',
			'common.close' => 'Fermer',
			'common.confirm' => 'Confirmer',
			'common.back' => 'Retour',
			'common.next' => 'Suivant',
			'common.done' => 'Terminé',
			'common.skip' => 'Ignorer',
			'common.search' => 'Rechercher',
			'common.filter' => 'Filtrer',
			'common.sort' => 'Trier',
			'common.all' => 'Tous',
			'common.save' => 'Enregistrer',
			'common.cancel' => 'Annuler',
			'common.delete' => 'Supprimer',
			'common.edit' => 'Modifier',
			'common.update' => 'Mettre à jour',
			'common.create' => 'Créer',
			'common.status' => 'Statut',
			'common.health' => 'Santé',
			'common.specs' => 'Spécifications',
			'common.dueSoon' => 'Bientôt dû',
			'common.uploadPhoto' => 'Téléverser une photo',
			'common.removePhoto' => 'Supprimer la photo',
			'common.connected' => 'Connecté',
			'common.offline' => 'Hors ligne',
			'common.active' => 'Actif',
			'common.maintenance' => 'Maintenance requise',
			'common.inactive' => 'Inactif',
			'common.notes' => 'Notes',
			'common.date' => 'Date',
			'common.title' => 'Titre',
			'common.cost' => 'Coût',
			'common.category' => 'Catégorie',
			'common.engine' => 'Moteur',
			'common.transmission' => 'Transmission',
			'common.mileage' => 'Kilométrage',
			'common.color' => 'Couleur',
			'common.colorName' => 'Nom de la couleur',
			'common.year' => 'Année',
			'common.overview' => 'Aperçu',
			'common.details' => 'Détails',
			'common.add' => 'Ajouter',
			'common.summary' => 'Résumé',
			'common.schedule' => 'Planification',
			'common.somethingWentWrong' => 'Une erreur est survenue',
			'common.couldNotLoadRecord' => 'Impossible de charger cet enregistrement. Vérifiez votre connexion et réessayez.',
			'common.selectDate' => 'Choisir une date',
			'common.required' => 'Ce champ est obligatoire',
			'common.invalidNumber' => 'Saisissez un nombre valide',
			'common.mustBePositive' => 'Doit être supérieur à zéro',
			'common.updated' => 'Mis à jour',
			'common.basicInformation' => 'Informations de base',
			'common.technicalDetails' => 'Détails techniques',
			'common.vinRegistration' => 'VIN et immatriculation',
			'common.systemMetadata' => 'Métadonnées système',
			'common.method' => 'Méthode',
			'common.created' => 'Créé le',
			'common.lastUpdated' => 'Dernière mise à jour',
			'common.colorCode' => 'Code couleur',
			'common.addVehiclePhoto' => 'Ajouter une photo du véhicule',
			'common.deleteCarConfirm' => 'Supprimer {name} ? Cette action est irréversible.',
			'common.notAvailable' => 'N/D',
			'errors.invalidCredentials' => 'E-mail ou mot de passe incorrect. Vérifiez vos identifiants et réessayez.',
			'errors.emailAlreadyExists' => 'Un compte existe déjà avec cet e-mail. Essayez de vous connecter ou de réinitialiser votre mot de passe.',
			'errors.userNotFound' => 'Aucun compte ne correspond à cette adresse e-mail.',
			'errors.accountInactive' => 'Votre compte est actuellement inactif. Contactez le support pour obtenir de l\'aide.',
			'errors.rateLimitExceeded' => 'Trop de tentatives en peu de temps. Veuillez patienter un instant avant de réessayer.',
			'errors.validationError' => 'Certains champs nécessitent votre attention. Vérifiez les détails ci-dessous.',
			'errors.networkError' => 'Impossible de joindre les serveurs Autivo. Vérifiez votre Wi-Fi ou vos données mobiles et réessayez.',
			'errors.internetRequired' => 'Une connexion Internet est nécessaire pour cette action. Connectez-vous puis réessayez.',
			'errors.timeout' => 'La requête a expiré. Vérifiez votre connexion et réessayez.',
			'errors.unknownError' => 'Une erreur inattendue s\'est produite. Veuillez réessayer.',
			'errors.sessionExpired' => 'Votre session a expiré pour votre sécurité. Veuillez vous reconnecter.',
			'errors.invalidPassword' => 'Le mot de passe saisi est incorrect. Veuillez le vérifier et réessayer.',
			'errors.invalidResetToken' => 'Ce lien de réinitialisation est invalide ou a expiré. Veuillez en demander un nouveau.',
			'errors.carNotFound' => 'Ce véhicule est introuvable. Il a peut-être été supprimé de votre garage.',
			'errors.maintenanceNotFound' => 'Cet enregistrement d\'entretien est introuvable. Il a peut-être été supprimé.',
			'errors.vinAlreadyExistsInGarage' => 'Un véhicule avec ce VIN existe déjà dans votre garage.',
			'errors.invalidVinFormat' => 'Le numéro VIN doit contenir 17 caractères (lettres et chiffres, sans I, O ni Q).',
			'errors.vinDecodeFailed' => 'Impossible de décoder ce VIN. Vérifiez les 17 caractères et réessayez.',
			'errors.licensePlateAlreadyExists' => 'Un véhicule avec cette plaque tunisienne existe déjà.',
			'errors.accessDenied' => 'Vous n\'avez pas l\'autorisation d\'effectuer cette action.',
			'errors.notFound' => 'L\'élément demandé est introuvable.',
			'errors.conflict' => 'Cette action entre en conflit avec des données existantes. Actualisez et réessayez.',
			'errors.missingParameter' => 'Des informations obligatoires sont manquantes. Veuillez remplir tous les champs requis.',
			'errors.malformedJson' => 'Le format des données envoyées est invalide. Veuillez réessayer.',
			'errors.internalServerError' => 'Nos serveurs ont rencontré une erreur interne. Réessayez dans quelques instants.',
			'errors.serverUnavailable' => 'Le service est temporairement indisponible. Patientez un instant et réessayez.',
			'errors.titleAuthError' => 'Problème de connexion',
			'errors.titleNetworkError' => 'Problème réseau',
			'errors.titleValidationError' => 'Vérifiez votre saisie',
			'errors.titleServerError' => 'Service indisponible',
			'errors.titleNotFound' => 'Introuvable',
			'errors.titleGenericError' => 'Une erreur est survenue',
			'errors.hintResetPassword' => 'Mot de passe oublié ? Vous pouvez le réinitialiser ci-dessous.',
			'errors.hintCheckConnection' => 'Vérifiez votre connexion Internet puis appuyez sur Réessayer.',
			'garage.garage' => 'Garage',
			'garage.addVehicle' => 'Ajouter un véhicule',
			'garage.addCar' => 'Ajouter une voiture',
			'garage.noVehicles' => 'Aucun véhicule pour l\'instant',
			'garage.noVehiclesSubtitle' => 'Ajoutez votre première voiture pour commencer',
			'garage.scanVin' => 'Scanner le VIN',
			'garage.manualEntry' => 'Saisie manuelle',
			'garage.vinDecode' => 'Décodage VIN',
			'garage.decode' => 'Décoder',
			'garage.make' => 'Marque',
			'garage.model' => 'Modèle',
			'garage.fuelType' => 'Type de carburant',
			'garage.vin' => 'VIN',
			'garage.licensePlate' => 'Plaque d\'immatriculation',
			'garage.serviceInterval' => 'Intervalle de service (km)',
			'garage.healthScore' => 'Score de santé',
			'garage.excellent' => 'Excellent',
			'garage.good' => 'Bon',
			'garage.fair' => 'Moyen',
			'garage.poor' => 'Mauvais',
			'garage.upcomingMaintenance' => 'Entretiens à venir',
			'garage.dashboardSubtitle' => 'Tout pour vos véhicules au même endroit',
			'garage.sectionVehicles' => 'Mes véhicules',
			'garage.vehicles' => 'Véhicules',
			'garage.active' => 'Actives',
			'garage.inMaintenance' => 'En maintenance',
			'garage.scanOrEnterVin' => 'Scanner ou saisir le VIN',
			'garage.vinDecodeSubtitle' => 'Saisissez un VIN de 17 caractères pour décoder les informations du véhicule',
			'garage.vinScanUnavailable' => 'Le scan par caméra n\'est pas encore disponible. Saisissez le VIN manuellement.',
			'garage.vinHint' => 'VIN à 17 caractères',
			'garage.colorNameHint' => 'Bleu nuit',
			'garage.decodedResult' => 'Résultat du décodage',
			'garage.addToGarage' => 'Ajouter au garage',
			'garage.trim' => 'Finition',
			'garage.source' => 'Source',
			'garage.confidence' => 'Confiance',
			'garage.bodyClass' => 'Carrosserie',
			'garage.drivetrain' => 'Transmission',
			'garage.missingFields' => 'Manquant : {fields}',
			'garage.browseCatalog' => 'Parcourir le catalogue',
			'garage.fromCatalog' => 'Depuis le catalogue',
			'marketplace.marketplace' => 'Marketplace',
			'marketplace.title' => 'Marketplace automobile',
			'marketplace.subtitle' => 'Achetez et vendez des véhicules en Tunisie',
			'marketplace.browse' => 'Explorer',
			'marketplace.myListings' => 'Mes annonces',
			'marketplace.messages' => 'Messages',
			'marketplace.listYourCar' => 'Déposer une annonce',
			'marketplace.searchHint' => 'Rechercher ville, gouvernorat, description...',
			'marketplace.allGovernorates' => 'Tous les gouvernorats',
			'marketplace.noListings' => 'Aucune annonce',
			'marketplace.noListingsSubtitle' => 'Soyez le premier à mettre un véhicule en vente',
			'marketplace.noMyListings' => 'Vous n\'avez aucune annonce',
			'marketplace.selectCar' => 'Sélectionnez votre véhicule',
			'marketplace.selectCarHint' => 'Choisissez un véhicule de votre garage',
			'marketplace.askingPrice' => 'Prix demandé (TND)',
			'marketplace.priceHint' => 'ex. 18500',
			'marketplace.description' => 'Description',
			'marketplace.descriptionHint' => 'État, kilométrage, options, motif de vente...',
			'marketplace.locationDetails' => 'Lieu',
			'marketplace.governorate' => 'Gouvernorat',
			'marketplace.city' => 'Ville',
			'marketplace.cityHint' => 'ex. La Marsa',
			'marketplace.address' => 'Adresse (facultatif)',
			'marketplace.addressHint' => 'Rue ou repère',
			'marketplace.pickOnMap' => 'Touchez la carte pour placer le point de rendez-vous',
			'marketplace.mapLocation' => 'Lieu sur la carte',
			'marketplace.privacy' => 'Ce que les acheteurs peuvent voir',
			'marketplace.showCarDetails' => 'Afficher les détails du véhicule',
			'marketplace.showCarDetailsSub' => 'Kilométrage, moteur, VIN, couleur et caractéristiques',
			'marketplace.showServiceHistory' => 'Afficher l\'historique d\'entretien',
			'marketplace.showServiceHistorySub' => 'Permettre aux acheteurs de consulter les entretiens',
			'marketplace.acceptOffers' => 'Accepter les propositions de prix',
			'marketplace.acceptOffersSub' => 'Les acheteurs peuvent proposer un prix',
			'marketplace.openForDiscussion' => 'Ouvert à la discussion',
			'marketplace.openForDiscussionSub' => 'Les acheteurs peuvent vous écrire',
			'marketplace.publishListing' => 'Publier l\'annonce',
			'marketplace.updateListing' => 'Enregistrer',
			'marketplace.editListing' => 'Modifier l\'annonce',
			'marketplace.markSold' => 'Marquer comme vendu',
			'marketplace.closeListing' => 'Clôturer l\'annonce',
			'marketplace.deleteListing' => 'Supprimer l\'annonce',
			'marketplace.active' => 'Active',
			'marketplace.sold' => 'Vendu',
			'marketplace.closed' => 'Clôturée',
			'marketplace.offers' => 'Propositions',
			'marketplace.offer' => 'Proposition',
			'marketplace.makeOffer' => 'Proposer un prix',
			'marketplace.yourOffer' => 'Votre proposition',
			'marketplace.yourOfferPending' => 'Votre proposition attend le vendeur',
			'marketplace.yourOfferAccepted' => 'Votre proposition a été acceptée',
			'marketplace.yourOfferRejected' => 'Votre proposition a été refusée',
			'marketplace.offerAmount' => 'Prix proposé (TND)',
			'marketplace.offerMessage' => 'Message au vendeur (facultatif)',
			'marketplace.offerMessageHint' => 'ex. Je peux payer comptant cette semaine',
			'marketplace.submitOffer' => 'Envoyer la proposition',
			'marketplace.offersDisabled' => 'Ce vendeur n\'accepte pas les propositions',
			'marketplace.noOffers' => 'Aucune proposition',
			'marketplace.accept' => 'Accepter',
			'marketplace.reject' => 'Refuser',
			'marketplace.accepted' => 'Acceptée',
			'marketplace.rejected' => 'Refusée',
			'marketplace.pending' => 'En attente',
			'marketplace.seller' => 'Vendeur',
			'marketplace.buyer' => 'Acheteur',
			'marketplace.startDiscussion' => 'Démarrer la discussion',
			'marketplace.openDiscussion' => 'Ouvrir la discussion',
			'marketplace.discussionClosed' => 'La discussion n\'est pas ouverte pour cette annonce',
			'marketplace.chat' => 'Discussion',
			'marketplace.typeMessage' => 'Écrivez un message...',
			'marketplace.send' => 'Envoyer',
			'marketplace.noMessages' => 'Aucun message. Dites bonjour !',
			'marketplace.live' => 'En direct',
			'marketplace.connecting' => 'Connexion...',
			'marketplace.reconnecting' => 'Reconnexion...',
			'marketplace.sellerDetailsHidden' => 'Le vendeur a choisi de masquer les détails du véhicule',
			'marketplace.serviceHistory' => 'Historique d\'entretien',
			'marketplace.noServiceHistory' => 'Aucun entretien enregistré',
			'marketplace.hiddenHistory' => 'Historique d\'entretien privé',
			'marketplace.hiddenDetails' => 'Détails du véhicule privés',
			'marketplace.contactSeller' => 'Contacter le vendeur',
			'marketplace.viewChat' => 'Ouvrir la discussion',
			'marketplace.selectCarFirst' => 'Sélectionnez d\'abord un véhicule de votre garage',
			'marketplace.createCarFirst' => 'Ajoutez un véhicule à votre garage pour le vendre ici',
			'marketplace.goToGarage' => 'Aller au garage',
			'marketplace.priceLabel' => 'Prix',
			'marketplace.locationLabel' => 'Lieu',
			'marketplace.listedBy' => 'Annonce publiée par',
			'marketplace.vehicleDetails' => 'Détails du véhicule',
			'marketplace.negotiable' => 'Propositions bienvenues',
			'marketplace.discussionOpen' => 'Ouvert à la discussion',
			'marketplace.noConversations' => 'Aucune discussion',
			'marketplace.noConversationsSubtitle' => 'Proposez un prix sur une annonce pour commencer',
			'marketplace.confirmDelete' => 'Supprimer cette annonce ainsi que ses propositions et messages ?',
			'marketplace.confirmMarkSold' => 'Marquer ce véhicule comme vendu ?',
			'marketplace.locationRequired' => 'Choisissez un gouvernorat, une ville et un point sur la carte',
			'marketplace.plateFormatHint' => 'Format tunisien : 241 تونس 1234 (7 chiffres)',
			'parts.parts' => 'Pièces',
			'parts.partStatus' => 'Statut de la pièce',
			'parts.original' => 'Origine',
			'parts.replaced' => 'Remplacé',
			'parts.serviced' => 'Entretien effectué',
			'parts.worn' => 'Usé',
			'parts.damaged' => 'Endommagé',
			'parts.replacedAt' => 'Remplacé le',
			'parts.mileageAtReplacement' => 'Kilométrage au remplacement',
			'parts.partStatusLegend' => 'Légende des statuts de pièces',
			'parts.engineParts' => 'Moteur et transmission',
			'parts.brakeParts' => 'Freins',
			'parts.suspensionParts' => 'Suspension',
			'parts.tireParts' => 'Pneus',
			'parts.bodyParts' => 'Carrosserie et extérieur',
			'parts.electricalParts' => 'Électrique',
			'parts.vehicleHealthMap' => 'Carte de santé du véhicule',
			'parts.tapZonesHint' => 'Touchez une zone pour mettre à jour son statut',
			'parts.partCategories' => 'Catégories de pièces',
			'parts.noPartsTracked' => 'Aucune pièce suivie',
			'parts.noPartsTrackedSubtitle' => 'Les pièces ajoutées apparaîtront ici, regroupées par système.',
			'parts.mileageAtMaintenance' => 'Kilométrage lors de l\'entretien',
			'parts.conditionDetailsHint' => 'Ajoutez des détails sur l\'état...',
			'profile.profile' => 'Profil',
			'profile.settings' => 'Paramètres',
			'profile.security' => 'Sécurité',
			'profile.changeEmail' => 'Changer l\'email',
			'profile.changePassword' => 'Changer le mot de passe',
			'profile.logout' => 'Déconnexion',
			'profile.language' => 'Langue',
			'profile.distanceUnit' => 'Unité de distance',
			'profile.currency' => 'Devise',
			'profile.preferences' => 'Préférences',
			'profile.avatar' => 'Avatar',
			'profile.removeAvatar' => 'Supprimer l\'avatar',
			'profile.selectImage' => 'Sélectionner une image',
			'profile.camera' => 'Appareil photo',
			'profile.gallery' => 'Galerie',
			'profile.changeEmailTitle' => 'Changer l\'adresse email',
			'profile.changePasswordTitle' => 'Changer le mot de passe',
			'profile.newEmail' => 'Nouvel email',
			'profile.emailChanged' => 'Email modifié avec succès',
			'profile.passwordChanged' => 'Mot de passe modifié avec succès. Veuillez vous reconnecter.',
			'profile.selectLanguage' => 'Sélectionner la langue',
			'profile.selectDistanceUnit' => 'Sélectionner l\'unité de distance',
			'profile.selectCurrency' => 'Sélectionner la devise',
			'profile.kilometers' => 'Kilomètres (km)',
			'profile.miles' => 'Miles (mi)',
			'profile.tunisianDinar' => 'Dinar tunisien (TND)',
			'profile.euro' => 'Euro (EUR)',
			'profile.usDollar' => 'Dollar US (USD)',
			'profile.english' => 'Anglais',
			'profile.french' => 'Français',
			'profile.arabic' => 'Arabe',
			'profile.darkMode' => 'Mode sombre',
			'profile.lightMode' => 'Mode clair',
			'profile.theme' => 'Thème',
			'profile.appearance' => 'Apparence',
			'profile.themeWhite' => 'Blanc',
			'profile.themeBlack' => 'Noir',
			'profile.themeNightOwl' => 'Couche-tard',
			'profile.about' => 'À propos',
			'profile.version' => 'Version',
			'profile.buildNumber' => 'Compilation',
			'profile.privacyPolicy' => 'Politique de confidentialité',
			'profile.termsOfService' => 'Conditions d\'utilisation',
			'profile.contactSupport' => 'Contacter le support',
			'profile.appDescription' => 'Gestion intelligente de véhicule et suivi d\'entretien',
			'profile.welcome' => 'Bienvenue sur Autivo',
			'profile.welcomeSubtitle' => 'Votre compagnon véhicule intelligent',
			'profile.onboardingGarageTitle' => 'Votre voiture, tout au même endroit',
			'profile.onboardingGarageSubtitle' => 'Retrouvez facilement toutes les informations de votre véhicule.',
			'profile.onboardingMaintenanceTitle' => 'Anticipez l\'entretien',
			'profile.onboardingMaintenanceSubtitle' => 'Suivez vos entretiens et sachez ce qui nécessite votre attention.',
			'profile.onboardingHealthTitle' => 'Gardez un œil sur votre voiture',
			'profile.onboardingHealthSubtitle' => 'Consultez l\'état de votre véhicule et prenez la route en confiance.',
			'profile.getStarted' => 'Commencer',
			'services.services' => 'Services',
			'services.maintenanceRecords' => 'Historique d\'entretien',
			'services.addMaintenance' => 'Ajouter un entretien',
			'services.maintenanceType' => 'Type',
			'services.nextServiceMileage' => 'Prochain service (km)',
			'services.nextServiceDue' => 'Prochain service dû',
			'services.nextServiceKm' => 'Prochain service (km)',
			'services.schedule' => 'Planification',
			'services.partsReplaced' => 'Pièces remplacées',
			'services.allPartsAdded' => 'Toutes les pièces sont ajoutées',
			'services.addPartsReplaced' => 'Ajouter des pièces remplacées',
			'services.recordNotFound' => 'Enregistrement introuvable',
			'services.overdue' => 'En retard',
			'services.allCaughtUp' => 'Tout est à jour !',
			'services.noUpcomingMaintenance' => 'Aucun entretien à venir pour ce véhicule.',
			'services.kmLeft' => 'km restants',
			'validation.emailRequired' => 'L\'email est obligatoire',
			'validation.emailInvalid' => 'Veuillez saisir une adresse email valide',
			'validation.passwordRequired' => 'Le mot de passe est obligatoire',
			'validation.passwordMinLength' => 'Le mot de passe doit contenir au moins {min} caractères',
			'validation.passwordMaxLength' => 'Le mot de passe doit contenir au maximum {max} caractères',
			'validation.passwordLowercase' => 'Le mot de passe doit contenir une lettre minuscule',
			'validation.passwordUppercase' => 'Le mot de passe doit contenir une lettre majuscule',
			'validation.passwordDigit' => 'Le mot de passe doit contenir un chiffre',
			'validation.passwordSpecial' => 'Le mot de passe doit contenir un caractère spécial',
			'validation.confirmPasswordRequired' => 'Veuillez confirmer votre mot de passe',
			'validation.passwordsMismatch' => 'Les mots de passe ne correspondent pas',
			'validation.fieldRequired' => '{field} est obligatoire',
			'validation.fieldMinLength' => '{field} doit contenir au moins {min} caractères',
			'validation.fieldMaxLength' => '{field} doit contenir au maximum {max} caractères',
			'validation.vinInvalid' => 'Le VIN doit comporter 17 caractères (lettres et chiffres, sans I, O, Q)',
			'validation.plateInvalid' => 'Saisissez une plaque tunisienne : 241 تونس 1234 (3 chiffres, تونس, 4 chiffres)',
			'validation.mileageInvalid' => 'Le kilométrage doit être un nombre positif ou nul',
			'validation.yearRequired' => 'L\'année est obligatoire',
			'validation.yearRange' => 'L\'année doit être comprise entre {min} et {max}',
			'validation.nonNegative' => '{field} doit être un nombre positif ou nul',
			'validation.thisField' => 'Ce champ',
			'validation.value' => 'Valeur',
			_ => null,
		};
	}
}
