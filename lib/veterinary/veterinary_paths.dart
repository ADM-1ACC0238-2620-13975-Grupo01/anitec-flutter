// Feature context: paths of the veterinary screens, apart from the routes so the screens can use them.

/// List of the clients of the veterinarian with their consent state.
const clientsPath = '/clients';

/// Where the veterinarian asks a rancher for access.
const addClientPath = '/clients/add';

/// Path pattern of the clinical history of an animal.
const patientHistoryPath = '/patient-history/:animalId';

/// Location of the clinical history of the animal with [animalId]; the scanner opens it with this.
String patientHistoryLocation(int animalId) => '/patient-history/$animalId';

/// The health record form of the sanitary module, opened for an animal. Literal on purpose: the
/// veterinary module does not import the routes of another module.
String healthFormLocation(int animalId) => '/health-form?animalId=$animalId';

/// The activity form of the sanitary module.
const activityFormLocation = '/activity-form';
