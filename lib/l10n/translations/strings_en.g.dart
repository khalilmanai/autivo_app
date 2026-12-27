///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$auth$en auth = Translations$auth$en._(_root);
	late final Translations$catalog$en catalog = Translations$catalog$en._(_root);
	late final Translations$common$en common = Translations$common$en._(_root);
	late final Translations$errors$en errors = Translations$errors$en._(_root);
	late final Translations$garage$en garage = Translations$garage$en._(_root);
	late final Translations$marketplace$en marketplace = Translations$marketplace$en._(_root);
	late final Translations$parts$en parts = Translations$parts$en._(_root);
	late final Translations$profile$en profile = Translations$profile$en._(_root);
	late final Translations$services$en services = Translations$services$en._(_root);
	late final Translations$validation$en validation = Translations$validation$en._(_root);
}

// Path: auth
class Translations$auth$en {
	Translations$auth$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Login'
	String get login => 'Login';

	/// en: 'Register'
	String get register => 'Register';

	/// en: 'Email'
	String get email => 'Email';

	/// en: 'Password'
	String get password => 'Password';

	/// en: 'Confirm Password'
	String get confirmPassword => 'Confirm Password';

	/// en: 'First Name'
	String get firstName => 'First Name';

	/// en: 'Last Name'
	String get lastName => 'Last Name';

	/// en: 'Forgot Password?'
	String get forgotPassword => 'Forgot Password?';

	/// en: 'Reset Password'
	String get resetPassword => 'Reset Password';

	/// en: 'New Password'
	String get newPassword => 'New Password';

	/// en: 'Current Password'
	String get currentPassword => 'Current Password';

	/// en: 'Don't have an account?'
	String get dontHaveAccount => 'Don\'t have an account?';

	/// en: 'Already have an account?'
	String get alreadyHaveAccount => 'Already have an account?';

	/// en: 'Sign Up'
	String get signUp => 'Sign Up';

	/// en: 'Sign In'
	String get signIn => 'Sign In';

	/// en: 'Signing in...'
	String get signingIn => 'Signing in...';

	/// en: 'Welcome back'
	String get welcomeBack => 'Welcome back';

	/// en: 'Sign in to manage your vehicles, services, and diagnostics.'
	String get signInSubtitle => 'Sign in to manage your vehicles, services, and diagnostics.';

	/// en: 'Switch account'
	String get useAnotherAccount => 'Switch account';

	/// en: 'Send Reset Link'
	String get sendResetLink => 'Send Reset Link';

	/// en: 'Reset Your Password'
	String get resetPasswordTitle => 'Reset Your Password';

	/// en: 'Enter your new password below'
	String get resetPasswordSubtitle => 'Enter your new password below';

	/// en: 'Enter your email and we'll send you a reset link'
	String get forgotPasswordSubtitle => 'Enter your email and we\'ll send you a reset link';

	/// en: 'Or continue with'
	String get orContinueWith => 'Or continue with';

	/// en: 'Google'
	String get google => 'Google';

	/// en: 'Google sign-in is not configured'
	String get googleSignInDisabled => 'Google sign-in is not configured';
}

// Path: catalog
class Translations$catalog$en {
	Translations$catalog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Catalog'
	String get catalog => 'Catalog';

	/// en: 'Vehicle Catalog'
	String get vehicleCatalog => 'Vehicle Catalog';

	/// en: 'Makes'
	String get makes => 'Makes';

	/// en: 'Models'
	String get models => 'Models';

	/// en: 'Specifications'
	String get specifications => 'Specifications';

	/// en: 'Engines'
	String get engines => 'Engines';

	/// en: 'Transmissions'
	String get transmissions => 'Transmissions';

	/// en: 'Search makes...'
	String get searchMakes => 'Search makes...';

	/// en: 'Search models...'
	String get searchModels => 'Search models...';

	/// en: 'Select a make'
	String get selectMake => 'Select a make';

	/// en: 'Select a model'
	String get selectModel => 'Select a model';

	/// en: 'Select a year'
	String get selectYear => 'Select a year';

	/// en: 'Fuel'
	String get fuel => 'Fuel';

	/// en: 'Body Class'
	String get bodyClass => 'Body Class';

	/// en: 'Engine'
	String get engine => 'Engine';

	/// en: 'Drivetrain'
	String get drivetrain => 'Drivetrain';

	/// en: 'Front-wheel drive'
	String get frontWheelDrive => 'Front-wheel drive';

	/// en: 'Rear-wheel drive'
	String get rearWheelDrive => 'Rear-wheel drive';

	/// en: 'All-wheel drive'
	String get allWheelDrive => 'All-wheel drive';

	/// en: 'Four-wheel drive'
	String get fourWheelDrive => 'Four-wheel drive';

	/// en: 'Two-wheel drive'
	String get twoWheelDrive => 'Two-wheel drive';

	/// en: 'No brands found'
	String get noMakesFound => 'No brands found';

	/// en: 'No models found'
	String get noModelsFound => 'No models found';

	/// en: 'No results'
	String get noResults => 'No results';

	/// en: 'Nothing matches your search.'
	String get nothingMatches => 'Nothing matches your search.';

	/// en: 'Clear search'
	String get clearSearch => 'Clear search';

	/// en: 'Configurations'
	String get configurations => 'Configurations';

	/// en: 'Select a vehicle'
	String get selectVehicle => 'Select a vehicle';

	/// en: 'Select a model first'
	String get selectModelFirst => 'Select a model first';

	/// en: 'Use this vehicle'
	String get useThisVehicle => 'Use this vehicle';

	/// en: 'Start over'
	String get startOver => 'Start over';

	/// en: 'Year:'
	String get yearLabel => 'Year:';

	/// en: 'gears'
	String get gearsUnit => 'gears';

	/// en: 'No data for this model yet'
	String get noYearsForModel => 'No data for this model yet';

	/// en: 'No configurations found'
	String get noConfigurations => 'No configurations found';

	/// en: 'No engines found'
	String get noEngines => 'No engines found';

	/// en: 'No transmissions found'
	String get noTransmissions => 'No transmissions found';
}

// Path: common
class Translations$common$en {
	Translations$common$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Autivo'
	String get appTitle => 'Autivo';

	/// en: 'Loading...'
	String get loading => 'Loading...';

	/// en: 'Error'
	String get error => 'Error';

	/// en: 'Success'
	String get success => 'Success';

	/// en: 'Retry'
	String get retry => 'Retry';

	/// en: 'Close'
	String get close => 'Close';

	/// en: 'Confirm'
	String get confirm => 'Confirm';

	/// en: 'Back'
	String get back => 'Back';

	/// en: 'Next'
	String get next => 'Next';

	/// en: 'Done'
	String get done => 'Done';

	/// en: 'Skip'
	String get skip => 'Skip';

	/// en: 'Search'
	String get search => 'Search';

	/// en: 'Filter'
	String get filter => 'Filter';

	/// en: 'Sort'
	String get sort => 'Sort';

	/// en: 'All'
	String get all => 'All';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Delete'
	String get delete => 'Delete';

	/// en: 'Edit'
	String get edit => 'Edit';

	/// en: 'Update'
	String get update => 'Update';

	/// en: 'Create'
	String get create => 'Create';

	/// en: 'Status'
	String get status => 'Status';

	/// en: 'Health'
	String get health => 'Health';

	/// en: 'Specs'
	String get specs => 'Specs';

	/// en: 'Due soon'
	String get dueSoon => 'Due soon';

	/// en: 'Upload photo'
	String get uploadPhoto => 'Upload photo';

	/// en: 'Remove photo'
	String get removePhoto => 'Remove photo';

	/// en: 'Connected'
	String get connected => 'Connected';

	/// en: 'Offline'
	String get offline => 'Offline';

	/// en: 'Active'
	String get active => 'Active';

	/// en: 'Maintenance Due'
	String get maintenance => 'Maintenance Due';

	/// en: 'Inactive'
	String get inactive => 'Inactive';

	/// en: 'Notes'
	String get notes => 'Notes';

	/// en: 'Date'
	String get date => 'Date';

	/// en: 'Title'
	String get title => 'Title';

	/// en: 'Cost'
	String get cost => 'Cost';

	/// en: 'Category'
	String get category => 'Category';

	/// en: 'Engine'
	String get engine => 'Engine';

	/// en: 'Transmission'
	String get transmission => 'Transmission';

	/// en: 'Mileage'
	String get mileage => 'Mileage';

	/// en: 'Color'
	String get color => 'Color';

	/// en: 'Color Name'
	String get colorName => 'Color Name';

	/// en: 'Year'
	String get year => 'Year';

	/// en: 'Overview'
	String get overview => 'Overview';

	/// en: 'Details'
	String get details => 'Details';

	/// en: 'Add'
	String get add => 'Add';

	/// en: 'Summary'
	String get summary => 'Summary';

	/// en: 'Schedule'
	String get schedule => 'Schedule';

	/// en: 'Something went wrong'
	String get somethingWentWrong => 'Something went wrong';

	/// en: 'We couldn't load this record. Check your connection and try again.'
	String get couldNotLoadRecord => 'We couldn\'t load this record. Check your connection and try again.';

	/// en: 'Select date'
	String get selectDate => 'Select date';

	/// en: 'This field is required'
	String get required => 'This field is required';

	/// en: 'Enter a valid number'
	String get invalidNumber => 'Enter a valid number';

	/// en: 'Must be greater than zero'
	String get mustBePositive => 'Must be greater than zero';

	/// en: 'Updated'
	String get updated => 'Updated';

	/// en: 'Basic Information'
	String get basicInformation => 'Basic Information';

	/// en: 'Technical Details'
	String get technicalDetails => 'Technical Details';

	/// en: 'VIN & Registration'
	String get vinRegistration => 'VIN & Registration';

	/// en: 'System Metadata'
	String get systemMetadata => 'System Metadata';

	/// en: 'Method'
	String get method => 'Method';

	/// en: 'Created'
	String get created => 'Created';

	/// en: 'Last updated'
	String get lastUpdated => 'Last updated';

	/// en: 'Color Code'
	String get colorCode => 'Color Code';

	/// en: 'Add vehicle photo'
	String get addVehiclePhoto => 'Add vehicle photo';

	/// en: 'Delete {name}? This action cannot be undone.'
	String get deleteCarConfirm => 'Delete {name}? This action cannot be undone.';

	/// en: 'N/A'
	String get notAvailable => 'N/A';
}

// Path: errors
class Translations$errors$en {
	Translations$errors$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Incorrect email or password. Please verify your credentials and try again.'
	String get invalidCredentials => 'Incorrect email or password. Please verify your credentials and try again.';

	/// en: 'An account with this email already exists. Try signing in or resetting your password.'
	String get emailAlreadyExists => 'An account with this email already exists. Try signing in or resetting your password.';

	/// en: 'We couldn't find an account matching this email address.'
	String get userNotFound => 'We couldn\'t find an account matching this email address.';

	/// en: 'Your account is currently inactive. Please contact support for assistance.'
	String get accountInactive => 'Your account is currently inactive. Please contact support for assistance.';

	/// en: 'Too many attempts in a short time. Please wait a moment and try again.'
	String get rateLimitExceeded => 'Too many attempts in a short time. Please wait a moment and try again.';

	/// en: 'Some fields need your attention. Please review the highlighted details below.'
	String get validationError => 'Some fields need your attention. Please review the highlighted details below.';

	/// en: 'Unable to reach Autivo servers. Check your Wi-Fi or mobile data and try again.'
	String get networkError => 'Unable to reach Autivo servers. Check your Wi-Fi or mobile data and try again.';

	/// en: 'An internet connection is required for this action. Connect and try again.'
	String get internetRequired => 'An internet connection is required for this action. Connect and try again.';

	/// en: 'The request took too long to respond. Check your connection and retry.'
	String get timeout => 'The request took too long to respond. Check your connection and retry.';

	/// en: 'Something unexpected went wrong. Please try again.'
	String get unknownError => 'Something unexpected went wrong. Please try again.';

	/// en: 'Your session has expired for your security. Please sign in again.'
	String get sessionExpired => 'Your session has expired for your security. Please sign in again.';

	/// en: 'The password you entered is incorrect. Please check it and try again.'
	String get invalidPassword => 'The password you entered is incorrect. Please check it and try again.';

	/// en: 'This password reset link is invalid or has expired. Please request a new one.'
	String get invalidResetToken => 'This password reset link is invalid or has expired. Please request a new one.';

	/// en: 'This vehicle could not be found. It may have been removed from your garage.'
	String get carNotFound => 'This vehicle could not be found. It may have been removed from your garage.';

	/// en: 'This maintenance record could not be found. It may have been deleted.'
	String get maintenanceNotFound => 'This maintenance record could not be found. It may have been deleted.';

	/// en: 'A vehicle with this VIN is already registered in your garage.'
	String get vinAlreadyExistsInGarage => 'A vehicle with this VIN is already registered in your garage.';

	/// en: 'The VIN must be 17 characters long (letters and digits, excluding I, O, and Q).'
	String get invalidVinFormat => 'The VIN must be 17 characters long (letters and digits, excluding I, O, and Q).';

	/// en: 'We couldn't decode that VIN. Double-check all 17 characters and try again.'
	String get vinDecodeFailed => 'We couldn\'t decode that VIN. Double-check all 17 characters and try again.';

	/// en: 'A car with this Tunisian license plate already exists.'
	String get licensePlateAlreadyExists => 'A car with this Tunisian license plate already exists.';

	/// en: 'You don't have permission to perform this action.'
	String get accessDenied => 'You don\'t have permission to perform this action.';

	/// en: 'The requested item could not be found.'
	String get notFound => 'The requested item could not be found.';

	/// en: 'This action conflicts with existing data. Refresh and try again.'
	String get conflict => 'This action conflicts with existing data. Refresh and try again.';

	/// en: 'Required information is missing. Please fill in all required fields.'
	String get missingParameter => 'Required information is missing. Please fill in all required fields.';

	/// en: 'The submitted data format is invalid. Please try again.'
	String get malformedJson => 'The submitted data format is invalid. Please try again.';

	/// en: 'Our servers encountered an internal error. Please try again in a few moments.'
	String get internalServerError => 'Our servers encountered an internal error. Please try again in a few moments.';

	/// en: 'The service is temporarily unavailable. Please wait a moment and retry.'
	String get serverUnavailable => 'The service is temporarily unavailable. Please wait a moment and retry.';

	/// en: 'Sign-in problem'
	String get titleAuthError => 'Sign-in problem';

	/// en: 'Connection issue'
	String get titleNetworkError => 'Connection issue';

	/// en: 'Check your input'
	String get titleValidationError => 'Check your input';

	/// en: 'Service unavailable'
	String get titleServerError => 'Service unavailable';

	/// en: 'Not found'
	String get titleNotFound => 'Not found';

	/// en: 'Something went wrong'
	String get titleGenericError => 'Something went wrong';

	/// en: 'Forgot your password? You can reset it below.'
	String get hintResetPassword => 'Forgot your password? You can reset it below.';

	/// en: 'Make sure you are online, then tap Retry.'
	String get hintCheckConnection => 'Make sure you are online, then tap Retry.';
}

// Path: garage
class Translations$garage$en {
	Translations$garage$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Garage'
	String get garage => 'Garage';

	/// en: 'Add Vehicle'
	String get addVehicle => 'Add Vehicle';

	/// en: 'Add Car'
	String get addCar => 'Add Car';

	/// en: 'No vehicles yet'
	String get noVehicles => 'No vehicles yet';

	/// en: 'Add your first car to get started'
	String get noVehiclesSubtitle => 'Add your first car to get started';

	/// en: 'Scan VIN'
	String get scanVin => 'Scan VIN';

	/// en: 'Manual Entry'
	String get manualEntry => 'Manual Entry';

	/// en: 'VIN Decode'
	String get vinDecode => 'VIN Decode';

	/// en: 'Decode'
	String get decode => 'Decode';

	/// en: 'Make'
	String get make => 'Make';

	/// en: 'Model'
	String get model => 'Model';

	/// en: 'Fuel Type'
	String get fuelType => 'Fuel Type';

	/// en: 'VIN'
	String get vin => 'VIN';

	/// en: 'License Plate'
	String get licensePlate => 'License Plate';

	/// en: 'Service Interval (km)'
	String get serviceInterval => 'Service Interval (km)';

	/// en: 'Health Score'
	String get healthScore => 'Health Score';

	/// en: 'Excellent'
	String get excellent => 'Excellent';

	/// en: 'Good'
	String get good => 'Good';

	/// en: 'Fair'
	String get fair => 'Fair';

	/// en: 'Poor'
	String get poor => 'Poor';

	/// en: 'Upcoming Maintenance'
	String get upcomingMaintenance => 'Upcoming Maintenance';

	/// en: 'Everything for your vehicles in one place'
	String get dashboardSubtitle => 'Everything for your vehicles in one place';

	/// en: 'My Vehicles'
	String get sectionVehicles => 'My Vehicles';

	/// en: 'Vehicles'
	String get vehicles => 'Vehicles';

	/// en: 'Active'
	String get active => 'Active';

	/// en: 'In maintenance'
	String get inMaintenance => 'In maintenance';

	/// en: 'Scan or enter VIN'
	String get scanOrEnterVin => 'Scan or enter VIN';

	/// en: 'Enter a 17-character VIN to decode vehicle information'
	String get vinDecodeSubtitle => 'Enter a 17-character VIN to decode vehicle information';

	/// en: 'Camera scanning is not available yet. Enter the VIN manually.'
	String get vinScanUnavailable => 'Camera scanning is not available yet. Enter the VIN manually.';

	/// en: '17-digit VIN'
	String get vinHint => '17-digit VIN';

	/// en: 'Midnight Blue'
	String get colorNameHint => 'Midnight Blue';

	/// en: 'Decoded Result'
	String get decodedResult => 'Decoded Result';

	/// en: 'Add to Garage'
	String get addToGarage => 'Add to Garage';

	/// en: 'Trim'
	String get trim => 'Trim';

	/// en: 'Source'
	String get source => 'Source';

	/// en: 'Confidence'
	String get confidence => 'Confidence';

	/// en: 'Body Class'
	String get bodyClass => 'Body Class';

	/// en: 'Drivetrain'
	String get drivetrain => 'Drivetrain';

	/// en: 'Missing: {fields}'
	String get missingFields => 'Missing: {fields}';

	/// en: 'Browse catalog'
	String get browseCatalog => 'Browse catalog';

	/// en: 'From catalog'
	String get fromCatalog => 'From catalog';
}

// Path: marketplace
class Translations$marketplace$en {
	Translations$marketplace$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Marketplace'
	String get marketplace => 'Marketplace';

	/// en: 'Car Marketplace'
	String get title => 'Car Marketplace';

	/// en: 'Buy and sell vehicles across Tunisia'
	String get subtitle => 'Buy and sell vehicles across Tunisia';

	/// en: 'Browse'
	String get browse => 'Browse';

	/// en: 'My Listings'
	String get myListings => 'My Listings';

	/// en: 'Messages'
	String get messages => 'Messages';

	/// en: 'List Your Car'
	String get listYourCar => 'List Your Car';

	/// en: 'Search city, governorate, description...'
	String get searchHint => 'Search city, governorate, description...';

	/// en: 'All governorates'
	String get allGovernorates => 'All governorates';

	/// en: 'No listings yet'
	String get noListings => 'No listings yet';

	/// en: 'Be the first to put a car up for sale'
	String get noListingsSubtitle => 'Be the first to put a car up for sale';

	/// en: 'You haven't listed a car yet'
	String get noMyListings => 'You haven\'t listed a car yet';

	/// en: 'Select your car'
	String get selectCar => 'Select your car';

	/// en: 'Choose a vehicle from your garage'
	String get selectCarHint => 'Choose a vehicle from your garage';

	/// en: 'Asking price (TND)'
	String get askingPrice => 'Asking price (TND)';

	/// en: 'e.g. 18500'
	String get priceHint => 'e.g. 18500';

	/// en: 'Description'
	String get description => 'Description';

	/// en: 'Condition, mileage, extras, reason for selling...'
	String get descriptionHint => 'Condition, mileage, extras, reason for selling...';

	/// en: 'Location details'
	String get locationDetails => 'Location details';

	/// en: 'Governorate'
	String get governorate => 'Governorate';

	/// en: 'City'
	String get city => 'City';

	/// en: 'e.g. La Marsa'
	String get cityHint => 'e.g. La Marsa';

	/// en: 'Address (optional)'
	String get address => 'Address (optional)';

	/// en: 'Street or landmark'
	String get addressHint => 'Street or landmark';

	/// en: 'Tap the map to set the exact meeting point'
	String get pickOnMap => 'Tap the map to set the exact meeting point';

	/// en: 'Meeting location'
	String get mapLocation => 'Meeting location';

	/// en: 'What buyers can see'
	String get privacy => 'What buyers can see';

	/// en: 'Show full car details'
	String get showCarDetails => 'Show full car details';

	/// en: 'Mileage, engine, VIN, color and specifications'
	String get showCarDetailsSub => 'Mileage, engine, VIN, color and specifications';

	/// en: 'Show maintenance & service history'
	String get showServiceHistory => 'Show maintenance & service history';

	/// en: 'Allow buyers to view service records'
	String get showServiceHistorySub => 'Allow buyers to view service records';

	/// en: 'Accept price suggestions'
	String get acceptOffers => 'Accept price suggestions';

	/// en: 'Buyers can suggest a price for this car'
	String get acceptOffersSub => 'Buyers can suggest a price for this car';

	/// en: 'Open for discussion'
	String get openForDiscussion => 'Open for discussion';

	/// en: 'Buyers can start a chat with you'
	String get openForDiscussionSub => 'Buyers can start a chat with you';

	/// en: 'Publish listing'
	String get publishListing => 'Publish listing';

	/// en: 'Save changes'
	String get updateListing => 'Save changes';

	/// en: 'Edit listing'
	String get editListing => 'Edit listing';

	/// en: 'Mark as sold'
	String get markSold => 'Mark as sold';

	/// en: 'Close listing'
	String get closeListing => 'Close listing';

	/// en: 'Delete listing'
	String get deleteListing => 'Delete listing';

	/// en: 'Active'
	String get active => 'Active';

	/// en: 'Sold'
	String get sold => 'Sold';

	/// en: 'Closed'
	String get closed => 'Closed';

	/// en: 'Offers'
	String get offers => 'Offers';

	/// en: 'Offer'
	String get offer => 'Offer';

	/// en: 'Suggest a price'
	String get makeOffer => 'Suggest a price';

	/// en: 'Your offer'
	String get yourOffer => 'Your offer';

	/// en: 'Your suggestion is awaiting the seller'
	String get yourOfferPending => 'Your suggestion is awaiting the seller';

	/// en: 'Your offer was accepted'
	String get yourOfferAccepted => 'Your offer was accepted';

	/// en: 'Your offer was declined'
	String get yourOfferRejected => 'Your offer was declined';

	/// en: 'Suggested price (TND)'
	String get offerAmount => 'Suggested price (TND)';

	/// en: 'Message to seller (optional)'
	String get offerMessage => 'Message to seller (optional)';

	/// en: 'e.g. I can pay cash this week'
	String get offerMessageHint => 'e.g. I can pay cash this week';

	/// en: 'Send suggestion'
	String get submitOffer => 'Send suggestion';

	/// en: 'This seller is not accepting price suggestions'
	String get offersDisabled => 'This seller is not accepting price suggestions';

	/// en: 'No offers yet'
	String get noOffers => 'No offers yet';

	/// en: 'Accept'
	String get accept => 'Accept';

	/// en: 'Decline'
	String get reject => 'Decline';

	/// en: 'Accepted'
	String get accepted => 'Accepted';

	/// en: 'Declined'
	String get rejected => 'Declined';

	/// en: 'Pending'
	String get pending => 'Pending';

	/// en: 'Seller'
	String get seller => 'Seller';

	/// en: 'Buyer'
	String get buyer => 'Buyer';

	/// en: 'Start discussion'
	String get startDiscussion => 'Start discussion';

	/// en: 'Open for discussion'
	String get openDiscussion => 'Open for discussion';

	/// en: 'Discussion is not open for this listing'
	String get discussionClosed => 'Discussion is not open for this listing';

	/// en: 'Chat'
	String get chat => 'Chat';

	/// en: 'Type a message...'
	String get typeMessage => 'Type a message...';

	/// en: 'Send'
	String get send => 'Send';

	/// en: 'No messages yet. Say hello!'
	String get noMessages => 'No messages yet. Say hello!';

	/// en: 'Live'
	String get live => 'Live';

	/// en: 'Connecting...'
	String get connecting => 'Connecting...';

	/// en: 'Reconnecting...'
	String get reconnecting => 'Reconnecting...';

	/// en: 'The seller chose to keep full vehicle details private'
	String get sellerDetailsHidden => 'The seller chose to keep full vehicle details private';

	/// en: 'Service history'
	String get serviceHistory => 'Service history';

	/// en: 'No service records'
	String get noServiceHistory => 'No service records';

	/// en: 'Service history is private'
	String get hiddenHistory => 'Service history is private';

	/// en: 'Vehicle details are private'
	String get hiddenDetails => 'Vehicle details are private';

	/// en: 'Message seller'
	String get contactSeller => 'Message seller';

	/// en: 'Open chat'
	String get viewChat => 'Open chat';

	/// en: 'Select a car from your garage first'
	String get selectCarFirst => 'Select a car from your garage first';

	/// en: 'Add a car to your garage to list it here'
	String get createCarFirst => 'Add a car to your garage to list it here';

	/// en: 'Go to Garage'
	String get goToGarage => 'Go to Garage';

	/// en: 'Price'
	String get priceLabel => 'Price';

	/// en: 'Location'
	String get locationLabel => 'Location';

	/// en: 'Listed by'
	String get listedBy => 'Listed by';

	/// en: 'Vehicle details'
	String get vehicleDetails => 'Vehicle details';

	/// en: 'Offers welcome'
	String get negotiable => 'Offers welcome';

	/// en: 'Open for discussion'
	String get discussionOpen => 'Open for discussion';

	/// en: 'No conversations yet'
	String get noConversations => 'No conversations yet';

	/// en: 'Suggest a price on a listing to start talking'
	String get noConversationsSubtitle => 'Suggest a price on a listing to start talking';

	/// en: 'Delete this listing and its offers/messages?'
	String get confirmDelete => 'Delete this listing and its offers/messages?';

	/// en: 'Mark this car as sold?'
	String get confirmMarkSold => 'Mark this car as sold?';

	/// en: 'Select a governorate, city and map point'
	String get locationRequired => 'Select a governorate, city and map point';

	/// en: 'Tunisian format: 241 تونس 1234 (7 digits)'
	String get plateFormatHint => 'Tunisian format: 241 تونس 1234 (7 digits)';
}

// Path: parts
class Translations$parts$en {
	Translations$parts$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Parts'
	String get parts => 'Parts';

	/// en: 'Part Status'
	String get partStatus => 'Part Status';

	/// en: 'Original'
	String get original => 'Original';

	/// en: 'Replaced'
	String get replaced => 'Replaced';

	/// en: 'Serviced'
	String get serviced => 'Serviced';

	/// en: 'Worn'
	String get worn => 'Worn';

	/// en: 'Damaged'
	String get damaged => 'Damaged';

	/// en: 'Replaced At'
	String get replacedAt => 'Replaced At';

	/// en: 'Mileage at Replacement'
	String get mileageAtReplacement => 'Mileage at Replacement';

	/// en: 'Part Status Legend'
	String get partStatusLegend => 'Part Status Legend';

	/// en: 'Engine & Drivetrain'
	String get engineParts => 'Engine & Drivetrain';

	/// en: 'Brakes'
	String get brakeParts => 'Brakes';

	/// en: 'Suspension'
	String get suspensionParts => 'Suspension';

	/// en: 'Tires'
	String get tireParts => 'Tires';

	/// en: 'Body & Exterior'
	String get bodyParts => 'Body & Exterior';

	/// en: 'Electrical'
	String get electricalParts => 'Electrical';

	/// en: 'Vehicle Health Map'
	String get vehicleHealthMap => 'Vehicle Health Map';

	/// en: 'Tap a zone to update its status'
	String get tapZonesHint => 'Tap a zone to update its status';

	/// en: 'Part Categories'
	String get partCategories => 'Part Categories';

	/// en: 'No parts tracked'
	String get noPartsTracked => 'No parts tracked';

	/// en: 'Parts you add will appear here grouped by system.'
	String get noPartsTrackedSubtitle => 'Parts you add will appear here grouped by system.';

	/// en: 'Mileage at maintenance'
	String get mileageAtMaintenance => 'Mileage at maintenance';

	/// en: 'Add any condition details...'
	String get conditionDetailsHint => 'Add any condition details...';
}

// Path: profile
class Translations$profile$en {
	Translations$profile$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Profile'
	String get profile => 'Profile';

	/// en: 'Settings'
	String get settings => 'Settings';

	/// en: 'Security'
	String get security => 'Security';

	/// en: 'Change Email'
	String get changeEmail => 'Change Email';

	/// en: 'Change Password'
	String get changePassword => 'Change Password';

	/// en: 'Logout'
	String get logout => 'Logout';

	/// en: 'Language'
	String get language => 'Language';

	/// en: 'Distance Unit'
	String get distanceUnit => 'Distance Unit';

	/// en: 'Currency'
	String get currency => 'Currency';

	/// en: 'Preferences'
	String get preferences => 'Preferences';

	/// en: 'Avatar'
	String get avatar => 'Avatar';

	/// en: 'Remove Avatar'
	String get removeAvatar => 'Remove Avatar';

	/// en: 'Select Image'
	String get selectImage => 'Select Image';

	/// en: 'Camera'
	String get camera => 'Camera';

	/// en: 'Gallery'
	String get gallery => 'Gallery';

	/// en: 'Change Email Address'
	String get changeEmailTitle => 'Change Email Address';

	/// en: 'Change Password'
	String get changePasswordTitle => 'Change Password';

	/// en: 'New Email'
	String get newEmail => 'New Email';

	/// en: 'Email changed successfully'
	String get emailChanged => 'Email changed successfully';

	/// en: 'Password changed successfully. Please sign in again.'
	String get passwordChanged => 'Password changed successfully. Please sign in again.';

	/// en: 'Select Language'
	String get selectLanguage => 'Select Language';

	/// en: 'Select Distance Unit'
	String get selectDistanceUnit => 'Select Distance Unit';

	/// en: 'Select Currency'
	String get selectCurrency => 'Select Currency';

	/// en: 'Kilometers (km)'
	String get kilometers => 'Kilometers (km)';

	/// en: 'Miles (mi)'
	String get miles => 'Miles (mi)';

	/// en: 'Tunisian Dinar (TND)'
	String get tunisianDinar => 'Tunisian Dinar (TND)';

	/// en: 'Euro (EUR)'
	String get euro => 'Euro (EUR)';

	/// en: 'US Dollar (USD)'
	String get usDollar => 'US Dollar (USD)';

	/// en: 'English'
	String get english => 'English';

	/// en: 'Français'
	String get french => 'Français';

	/// en: 'العربية'
	String get arabic => 'العربية';

	/// en: 'Dark Mode'
	String get darkMode => 'Dark Mode';

	/// en: 'Light Mode'
	String get lightMode => 'Light Mode';

	/// en: 'Theme'
	String get theme => 'Theme';

	/// en: 'Appearance'
	String get appearance => 'Appearance';

	/// en: 'White'
	String get themeWhite => 'White';

	/// en: 'Black'
	String get themeBlack => 'Black';

	/// en: 'Night Owl'
	String get themeNightOwl => 'Night Owl';

	/// en: 'About'
	String get about => 'About';

	/// en: 'Version'
	String get version => 'Version';

	/// en: 'Build'
	String get buildNumber => 'Build';

	/// en: 'Privacy Policy'
	String get privacyPolicy => 'Privacy Policy';

	/// en: 'Terms of Service'
	String get termsOfService => 'Terms of Service';

	/// en: 'Contact Support'
	String get contactSupport => 'Contact Support';

	/// en: 'Smart vehicle management and maintenance tracking'
	String get appDescription => 'Smart vehicle management and maintenance tracking';

	/// en: 'Welcome to Autivo'
	String get welcome => 'Welcome to Autivo';

	/// en: 'Your smart vehicle companion'
	String get welcomeSubtitle => 'Your smart vehicle companion';

	/// en: 'Your car, all in one place'
	String get onboardingGarageTitle => 'Your car, all in one place';

	/// en: 'Keep your vehicle details organized and easy to find.'
	String get onboardingGarageSubtitle => 'Keep your vehicle details organized and easy to find.';

	/// en: 'Stay ahead of maintenance'
	String get onboardingMaintenanceTitle => 'Stay ahead of maintenance';

	/// en: 'Track service records and know what needs attention next.'
	String get onboardingMaintenanceSubtitle => 'Track service records and know what needs attention next.';

	/// en: 'A clearer view of your car'
	String get onboardingHealthTitle => 'A clearer view of your car';

	/// en: 'See your vehicle's health and make every drive more confident.'
	String get onboardingHealthSubtitle => 'See your vehicle\'s health and make every drive more confident.';

	/// en: 'Get Started'
	String get getStarted => 'Get Started';
}

// Path: services
class Translations$services$en {
	Translations$services$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Services'
	String get services => 'Services';

	/// en: 'Maintenance Records'
	String get maintenanceRecords => 'Maintenance Records';

	/// en: 'Add Maintenance'
	String get addMaintenance => 'Add Maintenance';

	/// en: 'Type'
	String get maintenanceType => 'Type';

	/// en: 'Next Service Mileage'
	String get nextServiceMileage => 'Next Service Mileage';

	/// en: 'Next Service Due'
	String get nextServiceDue => 'Next Service Due';

	/// en: 'Next Service (km)'
	String get nextServiceKm => 'Next Service (km)';

	/// en: 'Schedule'
	String get schedule => 'Schedule';

	/// en: 'Parts Replaced'
	String get partsReplaced => 'Parts Replaced';

	/// en: 'All parts added'
	String get allPartsAdded => 'All parts added';

	/// en: 'Add parts replaced'
	String get addPartsReplaced => 'Add parts replaced';

	/// en: 'Record not found'
	String get recordNotFound => 'Record not found';

	/// en: 'Overdue'
	String get overdue => 'Overdue';

	/// en: 'All caught up!'
	String get allCaughtUp => 'All caught up!';

	/// en: 'No upcoming maintenance scheduled for this vehicle.'
	String get noUpcomingMaintenance => 'No upcoming maintenance scheduled for this vehicle.';

	/// en: 'km left'
	String get kmLeft => 'km left';
}

// Path: validation
class Translations$validation$en {
	Translations$validation$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Email is required'
	String get emailRequired => 'Email is required';

	/// en: 'Please enter a valid email address'
	String get emailInvalid => 'Please enter a valid email address';

	/// en: 'Password is required'
	String get passwordRequired => 'Password is required';

	/// en: 'Password must be at least {min} characters'
	String get passwordMinLength => 'Password must be at least {min} characters';

	/// en: 'Password must be at most {max} characters'
	String get passwordMaxLength => 'Password must be at most {max} characters';

	/// en: 'Password must contain a lowercase letter'
	String get passwordLowercase => 'Password must contain a lowercase letter';

	/// en: 'Password must contain an uppercase letter'
	String get passwordUppercase => 'Password must contain an uppercase letter';

	/// en: 'Password must contain a digit'
	String get passwordDigit => 'Password must contain a digit';

	/// en: 'Password must contain a special character'
	String get passwordSpecial => 'Password must contain a special character';

	/// en: 'Please confirm your password'
	String get confirmPasswordRequired => 'Please confirm your password';

	/// en: 'Passwords do not match'
	String get passwordsMismatch => 'Passwords do not match';

	/// en: '{field} is required'
	String get fieldRequired => '{field} is required';

	/// en: '{field} must be at least {min} characters'
	String get fieldMinLength => '{field} must be at least {min} characters';

	/// en: '{field} must be at most {max} characters'
	String get fieldMaxLength => '{field} must be at most {max} characters';

	/// en: 'VIN must be 17 characters (letters and numbers, no I, O, Q)'
	String get vinInvalid => 'VIN must be 17 characters (letters and numbers, no I, O, Q)';

	/// en: 'Enter a Tunisian plate: 241 تونس 1234 (3 digits, تونس, 4 digits)'
	String get plateInvalid => 'Enter a Tunisian plate: 241 تونس 1234 (3 digits, تونس, 4 digits)';

	/// en: 'Mileage must be a non-negative number'
	String get mileageInvalid => 'Mileage must be a non-negative number';

	/// en: 'Year is required'
	String get yearRequired => 'Year is required';

	/// en: 'Year must be between {min} and {max}'
	String get yearRange => 'Year must be between {min} and {max}';

	/// en: '{field} must be a non-negative number'
	String get nonNegative => '{field} must be a non-negative number';

	/// en: 'This field'
	String get thisField => 'This field';

	/// en: 'Value'
	String get value => 'Value';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'auth.login' => 'Login',
			'auth.register' => 'Register',
			'auth.email' => 'Email',
			'auth.password' => 'Password',
			'auth.confirmPassword' => 'Confirm Password',
			'auth.firstName' => 'First Name',
			'auth.lastName' => 'Last Name',
			'auth.forgotPassword' => 'Forgot Password?',
			'auth.resetPassword' => 'Reset Password',
			'auth.newPassword' => 'New Password',
			'auth.currentPassword' => 'Current Password',
			'auth.dontHaveAccount' => 'Don\'t have an account?',
			'auth.alreadyHaveAccount' => 'Already have an account?',
			'auth.signUp' => 'Sign Up',
			'auth.signIn' => 'Sign In',
			'auth.signingIn' => 'Signing in...',
			'auth.welcomeBack' => 'Welcome back',
			'auth.signInSubtitle' => 'Sign in to manage your vehicles, services, and diagnostics.',
			'auth.useAnotherAccount' => 'Switch account',
			'auth.sendResetLink' => 'Send Reset Link',
			'auth.resetPasswordTitle' => 'Reset Your Password',
			'auth.resetPasswordSubtitle' => 'Enter your new password below',
			'auth.forgotPasswordSubtitle' => 'Enter your email and we\'ll send you a reset link',
			'auth.orContinueWith' => 'Or continue with',
			'auth.google' => 'Google',
			'auth.googleSignInDisabled' => 'Google sign-in is not configured',
			'catalog.catalog' => 'Catalog',
			'catalog.vehicleCatalog' => 'Vehicle Catalog',
			'catalog.makes' => 'Makes',
			'catalog.models' => 'Models',
			'catalog.specifications' => 'Specifications',
			'catalog.engines' => 'Engines',
			'catalog.transmissions' => 'Transmissions',
			'catalog.searchMakes' => 'Search makes...',
			'catalog.searchModels' => 'Search models...',
			'catalog.selectMake' => 'Select a make',
			'catalog.selectModel' => 'Select a model',
			'catalog.selectYear' => 'Select a year',
			'catalog.fuel' => 'Fuel',
			'catalog.bodyClass' => 'Body Class',
			'catalog.engine' => 'Engine',
			'catalog.drivetrain' => 'Drivetrain',
			'catalog.frontWheelDrive' => 'Front-wheel drive',
			'catalog.rearWheelDrive' => 'Rear-wheel drive',
			'catalog.allWheelDrive' => 'All-wheel drive',
			'catalog.fourWheelDrive' => 'Four-wheel drive',
			'catalog.twoWheelDrive' => 'Two-wheel drive',
			'catalog.noMakesFound' => 'No brands found',
			'catalog.noModelsFound' => 'No models found',
			'catalog.noResults' => 'No results',
			'catalog.nothingMatches' => 'Nothing matches your search.',
			'catalog.clearSearch' => 'Clear search',
			'catalog.configurations' => 'Configurations',
			'catalog.selectVehicle' => 'Select a vehicle',
			'catalog.selectModelFirst' => 'Select a model first',
			'catalog.useThisVehicle' => 'Use this vehicle',
			'catalog.startOver' => 'Start over',
			'catalog.yearLabel' => 'Year:',
			'catalog.gearsUnit' => 'gears',
			'catalog.noYearsForModel' => 'No data for this model yet',
			'catalog.noConfigurations' => 'No configurations found',
			'catalog.noEngines' => 'No engines found',
			'catalog.noTransmissions' => 'No transmissions found',
			'common.appTitle' => 'Autivo',
			'common.loading' => 'Loading...',
			'common.error' => 'Error',
			'common.success' => 'Success',
			'common.retry' => 'Retry',
			'common.close' => 'Close',
			'common.confirm' => 'Confirm',
			'common.back' => 'Back',
			'common.next' => 'Next',
			'common.done' => 'Done',
			'common.skip' => 'Skip',
			'common.search' => 'Search',
			'common.filter' => 'Filter',
			'common.sort' => 'Sort',
			'common.all' => 'All',
			'common.save' => 'Save',
			'common.cancel' => 'Cancel',
			'common.delete' => 'Delete',
			'common.edit' => 'Edit',
			'common.update' => 'Update',
			'common.create' => 'Create',
			'common.status' => 'Status',
			'common.health' => 'Health',
			'common.specs' => 'Specs',
			'common.dueSoon' => 'Due soon',
			'common.uploadPhoto' => 'Upload photo',
			'common.removePhoto' => 'Remove photo',
			'common.connected' => 'Connected',
			'common.offline' => 'Offline',
			'common.active' => 'Active',
			'common.maintenance' => 'Maintenance Due',
			'common.inactive' => 'Inactive',
			'common.notes' => 'Notes',
			'common.date' => 'Date',
			'common.title' => 'Title',
			'common.cost' => 'Cost',
			'common.category' => 'Category',
			'common.engine' => 'Engine',
			'common.transmission' => 'Transmission',
			'common.mileage' => 'Mileage',
			'common.color' => 'Color',
			'common.colorName' => 'Color Name',
			'common.year' => 'Year',
			'common.overview' => 'Overview',
			'common.details' => 'Details',
			'common.add' => 'Add',
			'common.summary' => 'Summary',
			'common.schedule' => 'Schedule',
			'common.somethingWentWrong' => 'Something went wrong',
			'common.couldNotLoadRecord' => 'We couldn\'t load this record. Check your connection and try again.',
			'common.selectDate' => 'Select date',
			'common.required' => 'This field is required',
			'common.invalidNumber' => 'Enter a valid number',
			'common.mustBePositive' => 'Must be greater than zero',
			'common.updated' => 'Updated',
			'common.basicInformation' => 'Basic Information',
			'common.technicalDetails' => 'Technical Details',
			'common.vinRegistration' => 'VIN & Registration',
			'common.systemMetadata' => 'System Metadata',
			'common.method' => 'Method',
			'common.created' => 'Created',
			'common.lastUpdated' => 'Last updated',
			'common.colorCode' => 'Color Code',
			'common.addVehiclePhoto' => 'Add vehicle photo',
			'common.deleteCarConfirm' => 'Delete {name}? This action cannot be undone.',
			'common.notAvailable' => 'N/A',
			'errors.invalidCredentials' => 'Incorrect email or password. Please verify your credentials and try again.',
			'errors.emailAlreadyExists' => 'An account with this email already exists. Try signing in or resetting your password.',
			'errors.userNotFound' => 'We couldn\'t find an account matching this email address.',
			'errors.accountInactive' => 'Your account is currently inactive. Please contact support for assistance.',
			'errors.rateLimitExceeded' => 'Too many attempts in a short time. Please wait a moment and try again.',
			'errors.validationError' => 'Some fields need your attention. Please review the highlighted details below.',
			'errors.networkError' => 'Unable to reach Autivo servers. Check your Wi-Fi or mobile data and try again.',
			'errors.internetRequired' => 'An internet connection is required for this action. Connect and try again.',
			'errors.timeout' => 'The request took too long to respond. Check your connection and retry.',
			'errors.unknownError' => 'Something unexpected went wrong. Please try again.',
			'errors.sessionExpired' => 'Your session has expired for your security. Please sign in again.',
			'errors.invalidPassword' => 'The password you entered is incorrect. Please check it and try again.',
			'errors.invalidResetToken' => 'This password reset link is invalid or has expired. Please request a new one.',
			'errors.carNotFound' => 'This vehicle could not be found. It may have been removed from your garage.',
			'errors.maintenanceNotFound' => 'This maintenance record could not be found. It may have been deleted.',
			'errors.vinAlreadyExistsInGarage' => 'A vehicle with this VIN is already registered in your garage.',
			'errors.invalidVinFormat' => 'The VIN must be 17 characters long (letters and digits, excluding I, O, and Q).',
			'errors.vinDecodeFailed' => 'We couldn\'t decode that VIN. Double-check all 17 characters and try again.',
			'errors.licensePlateAlreadyExists' => 'A car with this Tunisian license plate already exists.',
			'errors.accessDenied' => 'You don\'t have permission to perform this action.',
			'errors.notFound' => 'The requested item could not be found.',
			'errors.conflict' => 'This action conflicts with existing data. Refresh and try again.',
			'errors.missingParameter' => 'Required information is missing. Please fill in all required fields.',
			'errors.malformedJson' => 'The submitted data format is invalid. Please try again.',
			'errors.internalServerError' => 'Our servers encountered an internal error. Please try again in a few moments.',
			'errors.serverUnavailable' => 'The service is temporarily unavailable. Please wait a moment and retry.',
			'errors.titleAuthError' => 'Sign-in problem',
			'errors.titleNetworkError' => 'Connection issue',
			'errors.titleValidationError' => 'Check your input',
			'errors.titleServerError' => 'Service unavailable',
			'errors.titleNotFound' => 'Not found',
			'errors.titleGenericError' => 'Something went wrong',
			'errors.hintResetPassword' => 'Forgot your password? You can reset it below.',
			'errors.hintCheckConnection' => 'Make sure you are online, then tap Retry.',
			'garage.garage' => 'Garage',
			'garage.addVehicle' => 'Add Vehicle',
			'garage.addCar' => 'Add Car',
			'garage.noVehicles' => 'No vehicles yet',
			'garage.noVehiclesSubtitle' => 'Add your first car to get started',
			'garage.scanVin' => 'Scan VIN',
			'garage.manualEntry' => 'Manual Entry',
			'garage.vinDecode' => 'VIN Decode',
			'garage.decode' => 'Decode',
			'garage.make' => 'Make',
			'garage.model' => 'Model',
			'garage.fuelType' => 'Fuel Type',
			'garage.vin' => 'VIN',
			'garage.licensePlate' => 'License Plate',
			'garage.serviceInterval' => 'Service Interval (km)',
			'garage.healthScore' => 'Health Score',
			'garage.excellent' => 'Excellent',
			'garage.good' => 'Good',
			'garage.fair' => 'Fair',
			'garage.poor' => 'Poor',
			'garage.upcomingMaintenance' => 'Upcoming Maintenance',
			'garage.dashboardSubtitle' => 'Everything for your vehicles in one place',
			'garage.sectionVehicles' => 'My Vehicles',
			'garage.vehicles' => 'Vehicles',
			'garage.active' => 'Active',
			'garage.inMaintenance' => 'In maintenance',
			'garage.scanOrEnterVin' => 'Scan or enter VIN',
			'garage.vinDecodeSubtitle' => 'Enter a 17-character VIN to decode vehicle information',
			'garage.vinScanUnavailable' => 'Camera scanning is not available yet. Enter the VIN manually.',
			'garage.vinHint' => '17-digit VIN',
			'garage.colorNameHint' => 'Midnight Blue',
			'garage.decodedResult' => 'Decoded Result',
			'garage.addToGarage' => 'Add to Garage',
			'garage.trim' => 'Trim',
			'garage.source' => 'Source',
			'garage.confidence' => 'Confidence',
			'garage.bodyClass' => 'Body Class',
			'garage.drivetrain' => 'Drivetrain',
			'garage.missingFields' => 'Missing: {fields}',
			'garage.browseCatalog' => 'Browse catalog',
			'garage.fromCatalog' => 'From catalog',
			'marketplace.marketplace' => 'Marketplace',
			'marketplace.title' => 'Car Marketplace',
			'marketplace.subtitle' => 'Buy and sell vehicles across Tunisia',
			'marketplace.browse' => 'Browse',
			'marketplace.myListings' => 'My Listings',
			'marketplace.messages' => 'Messages',
			'marketplace.listYourCar' => 'List Your Car',
			'marketplace.searchHint' => 'Search city, governorate, description...',
			'marketplace.allGovernorates' => 'All governorates',
			'marketplace.noListings' => 'No listings yet',
			'marketplace.noListingsSubtitle' => 'Be the first to put a car up for sale',
			'marketplace.noMyListings' => 'You haven\'t listed a car yet',
			'marketplace.selectCar' => 'Select your car',
			'marketplace.selectCarHint' => 'Choose a vehicle from your garage',
			'marketplace.askingPrice' => 'Asking price (TND)',
			'marketplace.priceHint' => 'e.g. 18500',
			'marketplace.description' => 'Description',
			'marketplace.descriptionHint' => 'Condition, mileage, extras, reason for selling...',
			'marketplace.locationDetails' => 'Location details',
			'marketplace.governorate' => 'Governorate',
			'marketplace.city' => 'City',
			'marketplace.cityHint' => 'e.g. La Marsa',
			'marketplace.address' => 'Address (optional)',
			'marketplace.addressHint' => 'Street or landmark',
			'marketplace.pickOnMap' => 'Tap the map to set the exact meeting point',
			'marketplace.mapLocation' => 'Meeting location',
			'marketplace.privacy' => 'What buyers can see',
			'marketplace.showCarDetails' => 'Show full car details',
			'marketplace.showCarDetailsSub' => 'Mileage, engine, VIN, color and specifications',
			'marketplace.showServiceHistory' => 'Show maintenance & service history',
			'marketplace.showServiceHistorySub' => 'Allow buyers to view service records',
			'marketplace.acceptOffers' => 'Accept price suggestions',
			'marketplace.acceptOffersSub' => 'Buyers can suggest a price for this car',
			'marketplace.openForDiscussion' => 'Open for discussion',
			'marketplace.openForDiscussionSub' => 'Buyers can start a chat with you',
			'marketplace.publishListing' => 'Publish listing',
			'marketplace.updateListing' => 'Save changes',
			'marketplace.editListing' => 'Edit listing',
			'marketplace.markSold' => 'Mark as sold',
			'marketplace.closeListing' => 'Close listing',
			'marketplace.deleteListing' => 'Delete listing',
			'marketplace.active' => 'Active',
			'marketplace.sold' => 'Sold',
			'marketplace.closed' => 'Closed',
			'marketplace.offers' => 'Offers',
			'marketplace.offer' => 'Offer',
			'marketplace.makeOffer' => 'Suggest a price',
			'marketplace.yourOffer' => 'Your offer',
			'marketplace.yourOfferPending' => 'Your suggestion is awaiting the seller',
			'marketplace.yourOfferAccepted' => 'Your offer was accepted',
			'marketplace.yourOfferRejected' => 'Your offer was declined',
			'marketplace.offerAmount' => 'Suggested price (TND)',
			'marketplace.offerMessage' => 'Message to seller (optional)',
			'marketplace.offerMessageHint' => 'e.g. I can pay cash this week',
			'marketplace.submitOffer' => 'Send suggestion',
			'marketplace.offersDisabled' => 'This seller is not accepting price suggestions',
			'marketplace.noOffers' => 'No offers yet',
			'marketplace.accept' => 'Accept',
			'marketplace.reject' => 'Decline',
			'marketplace.accepted' => 'Accepted',
			'marketplace.rejected' => 'Declined',
			'marketplace.pending' => 'Pending',
			'marketplace.seller' => 'Seller',
			'marketplace.buyer' => 'Buyer',
			'marketplace.startDiscussion' => 'Start discussion',
			'marketplace.openDiscussion' => 'Open for discussion',
			'marketplace.discussionClosed' => 'Discussion is not open for this listing',
			'marketplace.chat' => 'Chat',
			'marketplace.typeMessage' => 'Type a message...',
			'marketplace.send' => 'Send',
			'marketplace.noMessages' => 'No messages yet. Say hello!',
			'marketplace.live' => 'Live',
			'marketplace.connecting' => 'Connecting...',
			'marketplace.reconnecting' => 'Reconnecting...',
			'marketplace.sellerDetailsHidden' => 'The seller chose to keep full vehicle details private',
			'marketplace.serviceHistory' => 'Service history',
			'marketplace.noServiceHistory' => 'No service records',
			'marketplace.hiddenHistory' => 'Service history is private',
			'marketplace.hiddenDetails' => 'Vehicle details are private',
			'marketplace.contactSeller' => 'Message seller',
			'marketplace.viewChat' => 'Open chat',
			'marketplace.selectCarFirst' => 'Select a car from your garage first',
			'marketplace.createCarFirst' => 'Add a car to your garage to list it here',
			'marketplace.goToGarage' => 'Go to Garage',
			'marketplace.priceLabel' => 'Price',
			'marketplace.locationLabel' => 'Location',
			'marketplace.listedBy' => 'Listed by',
			'marketplace.vehicleDetails' => 'Vehicle details',
			'marketplace.negotiable' => 'Offers welcome',
			'marketplace.discussionOpen' => 'Open for discussion',
			'marketplace.noConversations' => 'No conversations yet',
			'marketplace.noConversationsSubtitle' => 'Suggest a price on a listing to start talking',
			'marketplace.confirmDelete' => 'Delete this listing and its offers/messages?',
			'marketplace.confirmMarkSold' => 'Mark this car as sold?',
			'marketplace.locationRequired' => 'Select a governorate, city and map point',
			'marketplace.plateFormatHint' => 'Tunisian format: 241 تونس 1234 (7 digits)',
			'parts.parts' => 'Parts',
			'parts.partStatus' => 'Part Status',
			'parts.original' => 'Original',
			'parts.replaced' => 'Replaced',
			'parts.serviced' => 'Serviced',
			'parts.worn' => 'Worn',
			'parts.damaged' => 'Damaged',
			'parts.replacedAt' => 'Replaced At',
			'parts.mileageAtReplacement' => 'Mileage at Replacement',
			'parts.partStatusLegend' => 'Part Status Legend',
			'parts.engineParts' => 'Engine & Drivetrain',
			'parts.brakeParts' => 'Brakes',
			'parts.suspensionParts' => 'Suspension',
			'parts.tireParts' => 'Tires',
			'parts.bodyParts' => 'Body & Exterior',
			'parts.electricalParts' => 'Electrical',
			'parts.vehicleHealthMap' => 'Vehicle Health Map',
			'parts.tapZonesHint' => 'Tap a zone to update its status',
			'parts.partCategories' => 'Part Categories',
			'parts.noPartsTracked' => 'No parts tracked',
			'parts.noPartsTrackedSubtitle' => 'Parts you add will appear here grouped by system.',
			'parts.mileageAtMaintenance' => 'Mileage at maintenance',
			'parts.conditionDetailsHint' => 'Add any condition details...',
			'profile.profile' => 'Profile',
			'profile.settings' => 'Settings',
			'profile.security' => 'Security',
			'profile.changeEmail' => 'Change Email',
			'profile.changePassword' => 'Change Password',
			'profile.logout' => 'Logout',
			'profile.language' => 'Language',
			'profile.distanceUnit' => 'Distance Unit',
			'profile.currency' => 'Currency',
			'profile.preferences' => 'Preferences',
			'profile.avatar' => 'Avatar',
			'profile.removeAvatar' => 'Remove Avatar',
			'profile.selectImage' => 'Select Image',
			'profile.camera' => 'Camera',
			'profile.gallery' => 'Gallery',
			'profile.changeEmailTitle' => 'Change Email Address',
			'profile.changePasswordTitle' => 'Change Password',
			'profile.newEmail' => 'New Email',
			'profile.emailChanged' => 'Email changed successfully',
			'profile.passwordChanged' => 'Password changed successfully. Please sign in again.',
			'profile.selectLanguage' => 'Select Language',
			'profile.selectDistanceUnit' => 'Select Distance Unit',
			'profile.selectCurrency' => 'Select Currency',
			'profile.kilometers' => 'Kilometers (km)',
			'profile.miles' => 'Miles (mi)',
			'profile.tunisianDinar' => 'Tunisian Dinar (TND)',
			'profile.euro' => 'Euro (EUR)',
			'profile.usDollar' => 'US Dollar (USD)',
			'profile.english' => 'English',
			'profile.french' => 'Français',
			'profile.arabic' => 'العربية',
			'profile.darkMode' => 'Dark Mode',
			'profile.lightMode' => 'Light Mode',
			'profile.theme' => 'Theme',
			'profile.appearance' => 'Appearance',
			'profile.themeWhite' => 'White',
			'profile.themeBlack' => 'Black',
			'profile.themeNightOwl' => 'Night Owl',
			'profile.about' => 'About',
			'profile.version' => 'Version',
			'profile.buildNumber' => 'Build',
			'profile.privacyPolicy' => 'Privacy Policy',
			'profile.termsOfService' => 'Terms of Service',
			'profile.contactSupport' => 'Contact Support',
			'profile.appDescription' => 'Smart vehicle management and maintenance tracking',
			'profile.welcome' => 'Welcome to Autivo',
			'profile.welcomeSubtitle' => 'Your smart vehicle companion',
			'profile.onboardingGarageTitle' => 'Your car, all in one place',
			'profile.onboardingGarageSubtitle' => 'Keep your vehicle details organized and easy to find.',
			'profile.onboardingMaintenanceTitle' => 'Stay ahead of maintenance',
			'profile.onboardingMaintenanceSubtitle' => 'Track service records and know what needs attention next.',
			'profile.onboardingHealthTitle' => 'A clearer view of your car',
			'profile.onboardingHealthSubtitle' => 'See your vehicle\'s health and make every drive more confident.',
			'profile.getStarted' => 'Get Started',
			'services.services' => 'Services',
			'services.maintenanceRecords' => 'Maintenance Records',
			'services.addMaintenance' => 'Add Maintenance',
			'services.maintenanceType' => 'Type',
			'services.nextServiceMileage' => 'Next Service Mileage',
			'services.nextServiceDue' => 'Next Service Due',
			'services.nextServiceKm' => 'Next Service (km)',
			'services.schedule' => 'Schedule',
			'services.partsReplaced' => 'Parts Replaced',
			'services.allPartsAdded' => 'All parts added',
			'services.addPartsReplaced' => 'Add parts replaced',
			'services.recordNotFound' => 'Record not found',
			'services.overdue' => 'Overdue',
			'services.allCaughtUp' => 'All caught up!',
			'services.noUpcomingMaintenance' => 'No upcoming maintenance scheduled for this vehicle.',
			'services.kmLeft' => 'km left',
			'validation.emailRequired' => 'Email is required',
			'validation.emailInvalid' => 'Please enter a valid email address',
			'validation.passwordRequired' => 'Password is required',
			'validation.passwordMinLength' => 'Password must be at least {min} characters',
			'validation.passwordMaxLength' => 'Password must be at most {max} characters',
			'validation.passwordLowercase' => 'Password must contain a lowercase letter',
			'validation.passwordUppercase' => 'Password must contain an uppercase letter',
			'validation.passwordDigit' => 'Password must contain a digit',
			'validation.passwordSpecial' => 'Password must contain a special character',
			'validation.confirmPasswordRequired' => 'Please confirm your password',
			'validation.passwordsMismatch' => 'Passwords do not match',
			'validation.fieldRequired' => '{field} is required',
			'validation.fieldMinLength' => '{field} must be at least {min} characters',
			'validation.fieldMaxLength' => '{field} must be at most {max} characters',
			'validation.vinInvalid' => 'VIN must be 17 characters (letters and numbers, no I, O, Q)',
			'validation.plateInvalid' => 'Enter a Tunisian plate: 241 تونس 1234 (3 digits, تونس, 4 digits)',
			'validation.mileageInvalid' => 'Mileage must be a non-negative number',
			'validation.yearRequired' => 'Year is required',
			'validation.yearRange' => 'Year must be between {min} and {max}',
			'validation.nonNegative' => '{field} must be a non-negative number',
			'validation.thisField' => 'This field',
			'validation.value' => 'Value',
			_ => null,
		};
	}
}
