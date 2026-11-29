// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'AniTec';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonLoading => 'Cargando…';

  @override
  String get commonShowPassword => 'Mostrar contraseña';

  @override
  String get commonHidePassword => 'Ocultar contraseña';

  @override
  String get errorNetwork =>
      'No se pudo conectar con el servidor. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get errorUnauthorized =>
      'Tu sesión no es válida. Inicia sesión de nuevo.';

  @override
  String get errorSessionExpired => 'Tu sesión expiró. Inicia sesión de nuevo.';

  @override
  String get errorForbidden => 'No tienes permiso para hacer esto.';

  @override
  String get errorNotFound => 'No se encontró el elemento solicitado.';

  @override
  String get errorConflict => 'Este elemento ya existe.';

  @override
  String get errorOutOfDate =>
      'Este elemento cambió en otro lugar. Revisa la nueva versión antes de guardar.';

  @override
  String get errorServer =>
      'El servidor tuvo un problema. Inténtalo más tarde.';

  @override
  String get errorUnknown => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get errorFieldRequired => 'Este campo es obligatorio';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get roleRancher => 'Ganadero';

  @override
  String get roleVeterinarian => 'Veterinario';

  @override
  String get authHeroChip => 'Gestión ganadera';

  @override
  String get authHeroTitle => 'Cuida a cada animal, desde cualquier campo.';

  @override
  String get authHeroSubtitle =>
      'Registros, historial sanitario y actividades para ganaderos y veterinarios.';

  @override
  String get authSignInTitle => 'Bienvenido de nuevo';

  @override
  String get authSignInSubtitle =>
      'Inicia sesión para continuar con tus registros ganaderos.';

  @override
  String get authSignInAction => 'Iniciar sesión';

  @override
  String get authUsername => 'Usuario';

  @override
  String get authPassword => 'Contraseña';

  @override
  String get authInvalidCredentials => 'Usuario o contraseña incorrectos.';

  @override
  String get authUnsupportedRole => 'Este tipo de cuenta no es compatible.';

  @override
  String get authReadTerms => 'Leer los Términos de Servicio';

  @override
  String get termsTitle => 'Términos de Servicio';

  @override
  String get termsIntro =>
      'Al crear una cuenta de AniTec aceptas los siguientes términos. Este texto es un borrador de trabajo preparado por el equipo y debe revisarse antes de su publicación.';

  @override
  String get termsSectionUseTitle => '1. Finalidad';

  @override
  String get termsSectionUseBody =>
      'AniTec ayuda a ganaderos y veterinarios a registrar animales, eventos sanitarios y actividades de la finca. No reemplaza el criterio profesional veterinario.';

  @override
  String get termsSectionAccountTitle => '2. Tu cuenta';

  @override
  String get termsSectionAccountBody =>
      'Eres responsable de la veracidad de la información que registres y de mantener tus credenciales en privado. Cada cuenta pertenece a una persona y a un solo rol.';

  @override
  String get termsSectionDataTitle => '3. Datos y privacidad';

  @override
  String get termsSectionDataBody =>
      'Almacenamos solo los datos necesarios para prestar el servicio: tu perfil, tus animales, fincas, registros sanitarios, actividades e información de suscripción. Los veterinarios solo ven a los ganaderos que aceptaron su solicitud, y el ganadero puede revocar ese acceso cuando quiera. No vendemos datos personales.';

  @override
  String get termsSectionEthicsTitle => '4. Uso profesional y ético';

  @override
  String get termsSectionEthicsBody =>
      'Los usuarios deben registrar información sanitaria veraz y respetar el bienestar animal. Los veterinarios deben seguir los principios éticos de su profesión y el código de ética de ingeniería de software de ACM/IEEE aplicable al uso de esta herramienta.';

  @override
  String get termsSectionPaymentsTitle => '5. Suscripciones y pagos';

  @override
  String get termsSectionPaymentsBody =>
      'Los planes de pago los procesa Stripe. AniTec no almacena números de tarjeta. Actualmente los pagos funcionan en modo de prueba.';

  @override
  String get termsSectionAvailabilityTitle => '6. Disponibilidad';

  @override
  String get termsSectionAvailabilityBody =>
      'El servicio se ofrece tal como está y puede no estar disponible durante mantenimientos. Los datos guardados en el dispositivo pueden sincronizarse después, cuando haya conexión.';

  @override
  String get termsSectionChangesTitle => '7. Cambios';

  @override
  String get termsSectionChangesBody =>
      'Estos términos pueden cambiar. Avisaremos dentro de la aplicación cuando ocurra.';

  @override
  String get menuMore => 'Más opciones';

  @override
  String get menuTerms => 'Términos de Servicio';

  @override
  String get menuSignOut => 'Cerrar sesión';

  @override
  String homeGreeting(String name) {
    return 'Hola, $name';
  }

  @override
  String get homeSubtitle => 'Así va tu ganado.';

  @override
  String get homeAllFarms => 'Todas las fincas';

  @override
  String get homeFarmFilter => 'Finca';

  @override
  String get homeMetricAnimals => 'Animales';

  @override
  String get homeMetricAttention => 'Requieren atención';

  @override
  String get homeMetricAttentionCaption => 'En observación o en tratamiento';

  @override
  String get homeMetricRecords => 'Registros sanitarios';

  @override
  String get homeMetricFollowUps => 'Seguimientos pendientes';

  @override
  String get homeMetricUpcoming => 'Próximas actividades';

  @override
  String get homeUpcomingTitle => 'Próximas actividades';

  @override
  String get homeUpcomingEmpty => 'No hay actividades próximas.';

  @override
  String get homeRecentTitle => 'Registros sanitarios recientes';

  @override
  String get homeRecentEmpty => 'Aún no hay registros sanitarios.';

  @override
  String get homeOfflineBanner =>
      'Sin conexión. Se muestran los últimos datos cargados.';

  @override
  String get homeRefreshFailedBanner =>
      'No se pudo actualizar. Se muestran los últimos datos cargados.';

  @override
  String get homeLoadingHint =>
      'Cargando tu ganado… el servidor puede tardar hasta un minuto en despertar.';

  @override
  String get healthType => 'Tipo';

  @override
  String get healthDescription => 'Descripción';

  @override
  String get healthVeterinarian => 'Veterinario';

  @override
  String get healthDiagnosis => 'Diagnóstico';

  @override
  String get healthTreatment => 'Tratamiento';

  @override
  String get healthPrescription => 'Receta';

  @override
  String get healthFollowUp => 'Notas de seguimiento';

  @override
  String get healthNextDue => 'Próxima fecha';

  @override
  String get healthTagFollowUp => 'Seguimiento';

  @override
  String get healthTagClosed => 'Cerrado';

  @override
  String get healthTypeIncident => 'Incidencia';

  @override
  String get healthTypeVaccine => 'Vacuna';

  @override
  String get healthTypeTreatment => 'Tratamiento';

  @override
  String get healthTypeDiagnosis => 'Diagnóstico';

  @override
  String get healthTypeCheckup => 'Revisión';

  @override
  String get activityType => 'Tipo';

  @override
  String get activityStatus => 'Estado';

  @override
  String get activityOverdue => 'Vencida';

  @override
  String get activityTypeHealth => 'Sanitario';

  @override
  String get activityTypeVetVisit => 'Visita veterinaria';

  @override
  String get activityTypeProduction => 'Productivo';

  @override
  String get activityTypeFinancial => 'Financiero';

  @override
  String get activityTypeReproductive => 'Reproductivo';

  @override
  String get activityTypeVaccination => 'Vacunación';

  @override
  String get activityTypeTreatmentFollowUp => 'Seguimiento de tratamiento';

  @override
  String get activityPriorityHigh => 'Alta';

  @override
  String get activityPriorityMedium => 'Media';

  @override
  String get activityPriorityLow => 'Baja';

  @override
  String get activityStatusPending => 'Pendiente';

  @override
  String get activityStatusScheduled => 'Programado';

  @override
  String get activityStatusCompleted => 'Completado';

  @override
  String get errorEmailTaken => 'Este correo ya está registrado.';

  @override
  String get errorUsernameTaken => 'Este nombre de usuario ya está en uso.';

  @override
  String get authCreateAccount => 'Crear una cuenta';

  @override
  String get authSignUpTitle => 'Crea tu cuenta';

  @override
  String get authSignUpSubtitle => 'Elige tu rol y completa tus datos.';

  @override
  String get authSignUpAction => 'Crear cuenta';

  @override
  String get authRoleLabel => 'Soy';

  @override
  String get authFullName => 'Nombre completo';

  @override
  String get authEmailOptional => 'Correo (opcional)';

  @override
  String get authConfirmPassword => 'Confirmar contraseña';

  @override
  String get authPasswordsDontMatch => 'Las contraseñas no coinciden.';

  @override
  String get authEmailInvalid => 'Ingresa un correo válido.';

  @override
  String get authAcceptTerms => 'Acepto los Términos de servicio';

  @override
  String get authTermsRequired => 'Debes aceptar los Términos de servicio.';

  @override
  String get authHaveAccount => 'Ya tengo una cuenta';

  @override
  String get navHome => 'Inicio';

  @override
  String get navAnimals => 'Animales';

  @override
  String get navPatients => 'Pacientes';

  @override
  String get navHealth => 'Sanidad';

  @override
  String get navActivities => 'Actividades';

  @override
  String get navMore => 'Más';

  @override
  String get scannerTooltip => 'Escanear el código de un animal';

  @override
  String get comingSoon => 'Esta sección está en construcción.';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get moreLanguage => 'Idioma';

  @override
  String get moreSignOutTitle => '¿Cerrar sesión?';

  @override
  String moreSignOutUnsynced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count cambios aún no se sincronizaron y se perderán si cierras sesión.',
      one: '1 cambio aún no se sincronizó y se perderá si cierras sesión.',
    );
    return '$_temp0';
  }

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios esperando sincronizar',
      one: '1 cambio esperando sincronizar',
    );
    return '$_temp0';
  }

  @override
  String syncFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios no se pudieron sincronizar',
      one: '1 cambio no se pudo sincronizar',
    );
    return '$_temp0';
  }

  @override
  String get syncRetry => 'Reintentar';

  @override
  String get syncDiscard => 'Descartar';

  @override
  String get recordPendingSync => 'Pendiente de sincronizar';

  @override
  String get conflictTitle => 'Este elemento cambió en otro lugar';

  @override
  String get conflictBody =>
      'Se cambió después de que lo abriste. Estos son los campos que difieren. Elige qué versión conservar.';

  @override
  String get conflictMine => 'Tuyo';

  @override
  String get conflictServer => 'Servidor';

  @override
  String get conflictKeepMine => 'Conservar la mía';

  @override
  String get conflictUseServer => 'Usar la del servidor';

  @override
  String get fieldTag => 'Código';

  @override
  String get fieldName => 'Nombre';

  @override
  String get fieldSpecies => 'Especie';

  @override
  String get fieldBreed => 'Raza';

  @override
  String get fieldGender => 'Sexo';

  @override
  String get fieldBirthDate => 'Fecha de nacimiento';

  @override
  String get fieldWeight => 'Peso';

  @override
  String get fieldStatus => 'Estado';

  @override
  String get fieldSource => 'Origen';

  @override
  String get fieldAgeRange => 'Rango de edad';

  @override
  String get fieldType => 'Tipo';

  @override
  String get fieldDate => 'Fecha';

  @override
  String get fieldDescription => 'Descripción';

  @override
  String get fieldVeterinarian => 'Veterinario';

  @override
  String get fieldDiagnosis => 'Diagnóstico';

  @override
  String get fieldTreatment => 'Tratamiento';

  @override
  String get fieldPrescription => 'Prescripción';

  @override
  String get fieldFollowUp => 'Notas de seguimiento';

  @override
  String get fieldNextDueDate => 'Próxima fecha';

  @override
  String get fieldTitle => 'Título';

  @override
  String get fieldPriority => 'Prioridad';

  @override
  String get fieldCategory => 'Categoría';

  @override
  String get fieldAmount => 'Monto';

  @override
  String get livestockSave => 'Guardar';

  @override
  String get livestockEdit => 'Editar';

  @override
  String get livestockDelete => 'Eliminar';

  @override
  String get livestockSearch => 'Buscar';

  @override
  String get livestockConfirmDeleteTitle => 'Confirmar eliminación';

  @override
  String get livestockSearchHint =>
      'Buscar por código, nombre, especie, raza, finca o estado';

  @override
  String get livestockFilters => 'Filtros';

  @override
  String get livestockFilterHerd => 'Finca';

  @override
  String get livestockFilterCorral => 'Corral';

  @override
  String get livestockFilterSpecies => 'Animal';

  @override
  String get livestockFilterStatus => 'Estado';

  @override
  String get livestockAllHerds => 'Todas las fincas';

  @override
  String get livestockAllCorrals => 'Todos los corrales';

  @override
  String get livestockAllSpecies => 'Todos los animales';

  @override
  String get livestockAllStatuses => 'Todos los estados';

  @override
  String get livestockClearFilters => 'Quitar filtros';

  @override
  String livestockAnimalsCount(int shown, int total) {
    return '$shown de $total animales';
  }

  @override
  String get livestockAnimalsEmpty => 'Aún no hay animales registrados.';

  @override
  String get livestockAnimalsEmptySearch =>
      'Ningún animal coincide con tu búsqueda.';

  @override
  String get livestockAnimalsArchivedEmpty => 'No hay animales archivados.';

  @override
  String get livestockAnimalsNew => 'Nuevo animal';

  @override
  String get livestockTabActive => 'Activos';

  @override
  String livestockTabArchived(int count) {
    return 'Archivados ($count)';
  }

  @override
  String livestockSelectedCount(int count) {
    return '$count seleccionados';
  }

  @override
  String get livestockSelectAll => 'Seleccionar todos';

  @override
  String get livestockClearSelection => 'Quitar selección';

  @override
  String get livestockChangeStatus => 'Cambiar estado';

  @override
  String get livestockArchive => 'Archivar';

  @override
  String get livestockRestore => 'Devolver al hato';

  @override
  String get livestockArchiveSelected => 'Archivar seleccionados';

  @override
  String get livestockRestoreSelected =>
      'Restaurar seleccionados (cambiar estado)';

  @override
  String get livestockDeleteSelected => 'Eliminar seleccionados';

  @override
  String get livestockStatusDialogTitle =>
      'Estado para los animales seleccionados';

  @override
  String livestockConfirmDeleteOne(String name) {
    return '¿Eliminar a $name? Esta acción no se puede deshacer.';
  }

  @override
  String livestockConfirmDeleteMany(int count) {
    return '¿Eliminar $count animales? Esta acción no se puede deshacer.';
  }

  @override
  String livestockConfirmStatus(int count, String status) {
    return '¿Marcar $count animales como $status?';
  }

  @override
  String livestockConfirmArchiveOne(String name) {
    return '¿Archivar a $name? Su ficha y su historial se conservan, pero deja de contarse en el hato. Puedes restaurarlo después.';
  }

  @override
  String livestockConfirmArchiveMany(int count) {
    return '¿Archivar $count animales? Sus fichas e historial se conservan, pero dejan de contarse en el hato. Puedes restaurarlos después.';
  }

  @override
  String get livestockSaved => 'Cambios guardados.';

  @override
  String get livestockArchived => 'Archivado. Lo encuentras en Archivados.';

  @override
  String get livestockRestored => 'Devuelto al hato como saludable.';

  @override
  String get livestockDeleted => 'Eliminado.';

  @override
  String get livestockPendingSelectHint =>
      'Los animales pendientes de sincronizar aún no se pueden cambiar.';

  @override
  String get livestockDetailTitle => 'Ficha técnica del animal';

  @override
  String get livestockNoPhoto => 'Sin foto';

  @override
  String get livestockNotFound => 'Este animal no está disponible.';

  @override
  String get livestockFieldTag => 'Código';

  @override
  String get livestockFieldName => 'Nombre';

  @override
  String get livestockFieldSpecies => 'Animal';

  @override
  String get livestockFieldBreed => 'Raza';

  @override
  String get livestockFieldGender => 'Sexo';

  @override
  String get livestockFieldBirthDate => 'Nacimiento';

  @override
  String get livestockFieldWeight => 'Peso (kg)';

  @override
  String get livestockFieldStatus => 'Estado';

  @override
  String get livestockFieldHerd => 'Finca';

  @override
  String get livestockFieldCorral => 'Corral';

  @override
  String get livestockFieldSource => 'Procedencia';

  @override
  String get livestockFieldAgeRange => 'Rango de edad aproximada';

  @override
  String get livestockFieldPhoto => 'Foto';

  @override
  String get livestockNoBirthDate => 'Sin fecha';

  @override
  String get livestockNoCorral => 'Sin corral';

  @override
  String get livestockSelect => 'Seleccionar';

  @override
  String get livestockFormNew => 'Registrar animal';

  @override
  String get livestockFormEdit => 'Editar animal';

  @override
  String get livestockFormSubtitle =>
      'Completa la ficha para iniciar el seguimiento de este animal.';

  @override
  String get livestockModeIndividual => 'Individual';

  @override
  String get livestockModeBulk => 'Varios (corral)';

  @override
  String get livestockQuantity => 'Cantidad de animales';

  @override
  String get livestockBulkHint =>
      'Se crea un registro por animal, con un código generado a partir del nombre del corral.';

  @override
  String get livestockBatchName => 'Nombre base (opcional)';

  @override
  String get livestockBatchNamePlaceholder => 'Ej.: polloComercio';

  @override
  String get livestockBatchNameHint =>
      'Cada animal recibe este nombre seguido de un número (polloComercio-001, polloComercio-002…). Déjalo vacío para usar el código generado.';

  @override
  String livestockBatchNamePreview(String first, String last) {
    return 'Nombres: $first … $last. La numeración continúa después del último ya usado.';
  }

  @override
  String livestockBatchNamePreviewOne(String name) {
    return 'Nombre: $name';
  }

  @override
  String get livestockBulkPhotoHint =>
      'Recomendamos que la foto sea del corral con todos los animales, no de uno solo.';

  @override
  String get livestockNoCorralsForHerd =>
      'Esta finca todavía no tiene corrales.';

  @override
  String get livestockCreateCorral => 'Crear un corral';

  @override
  String get livestockChooseDate => 'Elegir fecha';

  @override
  String get livestockClearDate => 'Quitar fecha';

  @override
  String get livestockInvalidWeight => 'Ingresa un peso válido';

  @override
  String get livestockErrorPlacement =>
      'El corral no pertenece a la finca seleccionada.';

  @override
  String get livestockErrorBatchSize => 'Ingresa un número entre 1 y 500.';

  @override
  String get livestockSavedOffline =>
      'Guardado en este dispositivo. Se enviará cuando vuelvas a tener conexión.';

  @override
  String livestockBatchCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animales registrados.',
      one: '1 animal registrado.',
    );
    return '$_temp0';
  }

  @override
  String get livestockPhotoTake => 'Tomar foto';

  @override
  String get livestockPhotoChoose => 'Elegir de la galería';

  @override
  String get livestockPhotoRemove => 'Quitar foto';

  @override
  String get livestockPhotoUploading => 'Subiendo foto…';

  @override
  String get livestockPhotoError =>
      'No se pudo subir la foto. Inténtalo de nuevo.';

  @override
  String get livestockPhotoCameraDenied =>
      'Se denegó el permiso de cámara. Aún puedes elegir una foto de la galería.';

  @override
  String get livestockPhotoCameraUnavailable =>
      'Este dispositivo no tiene cámara disponible.';

  @override
  String get livestockStatusHealthy => 'Saludable';

  @override
  String get livestockStatusObservation => 'En observación';

  @override
  String get livestockStatusInTreatment => 'En tratamiento';

  @override
  String get livestockStatusSold => 'Vendido';

  @override
  String get livestockStatusArchived => 'Archivado';

  @override
  String get livestockSpeciesCattle => 'Bovino';

  @override
  String get livestockSpeciesSheep => 'Ovino';

  @override
  String get livestockSpeciesGoat => 'Caprino';

  @override
  String get livestockSpeciesPig => 'Porcino';

  @override
  String get livestockSpeciesHorse => 'Equino';

  @override
  String get livestockSpeciesChicken => 'Pollo';

  @override
  String get livestockSpeciesDuck => 'Pato';

  @override
  String get livestockSpeciesHen => 'Gallina';

  @override
  String get livestockSpeciesTurkey => 'Pavo';

  @override
  String get livestockSpeciesGuineaPig => 'Cuy';

  @override
  String get livestockSpeciesOther => 'Otro';

  @override
  String get livestockGenderFemale => 'Hembra';

  @override
  String get livestockGenderMale => 'Macho';

  @override
  String get livestockGenderMixed => 'Mixto';

  @override
  String get livestockSourcePurchased => 'Comprado';

  @override
  String get livestockSourceBornOnFarm => 'Nacido en la finca';

  @override
  String get livestockSourceDonation => 'Donación';

  @override
  String get livestockSourceOther => 'Otro';

  @override
  String get livestockAgeYoung => 'Cría';

  @override
  String get livestockAgeJuvenile => 'Juvenil';

  @override
  String get livestockAgeAdult => 'Adulto';

  @override
  String get livestockHerdTypePoultry => 'Aves';

  @override
  String get livestockHerdsTitle => 'Fincas';

  @override
  String get livestockHerdsSubtitle =>
      'Administra tus fincas o unidades ganaderas.';

  @override
  String get livestockHerdsEmpty => 'Aún no hay fincas registradas.';

  @override
  String get livestockHerdsNew => 'Nueva finca';

  @override
  String get livestockHerdFormNew => 'Nueva finca';

  @override
  String get livestockHerdFormEdit => 'Editar finca';

  @override
  String get livestockHerdFormSubtitle =>
      'Las fincas agrupan tus corrales y animales.';

  @override
  String get livestockHerdName => 'Nombre de la finca';

  @override
  String get livestockHerdLocation => 'Ubicación';

  @override
  String get livestockHerdOwner => 'Propietario';

  @override
  String get livestockHerdMainType => 'Ganado principal';

  @override
  String livestockHerdConfirmDelete(String name) {
    return '¿Eliminar la finca $name?';
  }

  @override
  String get livestockHerdDeleteBlocked =>
      'Esta finca aún tiene corrales o animales. Muévelos o elimínalos primero.';

  @override
  String livestockCountCorrals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corrales',
      one: '1 corral',
    );
    return '$_temp0';
  }

  @override
  String livestockCountAnimals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animales',
      one: '1 animal',
    );
    return '$_temp0';
  }

  @override
  String get livestockCorralsTitle => 'Corrales';

  @override
  String get livestockCorralsSubtitle =>
      'Administra los corrales o recintos físicos dentro de tus fincas.';

  @override
  String get livestockCorralsEmpty => 'Aún no hay corrales registrados.';

  @override
  String get livestockCorralsNew => 'Nuevo corral';

  @override
  String get livestockCorralFormNew => 'Nuevo corral';

  @override
  String get livestockCorralFormEdit => 'Editar corral';

  @override
  String get livestockCorralFormSubtitle =>
      'Los animales se registran dentro de un corral.';

  @override
  String get livestockCorralName => 'Nombre del corral';

  @override
  String get livestockCorralHerd => 'Finca';

  @override
  String get livestockCorralNoHerds =>
      'Primero crea una finca para agregar corrales.';

  @override
  String livestockCorralConfirmDelete(String name) {
    return '¿Eliminar el corral $name?';
  }

  @override
  String livestockCorralConfirmDeleteWithAnimals(String name, int count) {
    return '¿Eliminar el corral $name? Sus $count animales quedarán sin corral.';
  }

  @override
  String get sanitaryEmpty => 'Aún no hay registros sanitarios.';

  @override
  String get sanitaryNoMatches => 'Ningún registro coincide con los filtros.';

  @override
  String get sanitaryNew => 'Nuevo registro';

  @override
  String get sanitaryFilterAllTypes => 'Todos';

  @override
  String get sanitaryFilterAnimal => 'Animal';

  @override
  String get sanitaryFilterAllAnimals => 'Todos los animales';

  @override
  String get sanitaryEdit => 'Editar';

  @override
  String get sanitaryDelete => 'Eliminar';

  @override
  String get sanitaryMoreActions => 'Más acciones';

  @override
  String get sanitaryDeleteTitle => 'Confirmar eliminación';

  @override
  String get sanitaryDeleteConfirm =>
      '¿Eliminar este registro sanitario? Esta acción no se puede deshacer.';

  @override
  String get sanitaryDeleted => 'Registro eliminado';

  @override
  String get sanitaryFormNew => 'Nuevo registro sanitario';

  @override
  String get sanitaryFormEdit => 'Editar registro sanitario';

  @override
  String get sanitaryFormSubtitle =>
      'Registra una incidencia, vacuna, tratamiento o revisión.';

  @override
  String get sanitaryNoAnimals =>
      'Registra primero un animal para añadir registros sanitarios.';

  @override
  String get sanitaryAnimal => 'Animal';

  @override
  String get sanitarySelect => 'Seleccionar';

  @override
  String get sanitaryDate => 'Fecha';

  @override
  String get sanitaryNextDueOptional => 'Próxima fecha (opcional)';

  @override
  String get sanitaryNextDueInvalid =>
      'El próximo control debe ser un día posterior a la fecha del registro.';

  @override
  String get sanitaryChooseDate => 'Elegir fecha';

  @override
  String get sanitaryClearDate => 'Borrar fecha';

  @override
  String get sanitarySave => 'Guardar';

  @override
  String get sanitarySaveError => 'No se pudo guardar el registro.';

  @override
  String get sanitarySaved => 'Registro guardado';

  @override
  String get sanitarySavedOffline =>
      'Guardado en este dispositivo. Se sincronizará cuando vuelvas a tener conexión.';

  @override
  String sanitaryFollowUpActivityTitle(String animal) {
    return 'Control de seguimiento: $animal';
  }

  @override
  String get activitiesEmpty => 'No hay actividades programadas.';

  @override
  String get activitiesNoMatches => 'Ninguna actividad coincide con el filtro.';

  @override
  String get activitiesNew => 'Nueva actividad';

  @override
  String get activitiesFilterAll => 'Todas';

  @override
  String get activitiesFilterOpen => 'Abiertas';

  @override
  String get activitiesFilterAttended => 'Atendidas';

  @override
  String get activitiesFilterCancelled => 'Canceladas';

  @override
  String get activitiesStatusCancelled => 'Cancelado';

  @override
  String get activitiesAttend => 'Marcar como atendida';

  @override
  String get activitiesReschedule => 'Reprogramar';

  @override
  String get activitiesEdit => 'Editar';

  @override
  String get activitiesDelete => 'Eliminar';

  @override
  String get activitiesMoreActions => 'Más acciones';

  @override
  String get activitiesCancelAction => 'Cancelar actividad';

  @override
  String activitiesCancelConfirm(String title) {
    return '¿Cancelar $title? Seguirá en tu lista como cancelada y no recibirás más recordatorios de ella.';
  }

  @override
  String get activitiesKeep => 'Conservarla';

  @override
  String get activitiesDeleteTitle => 'Confirmar eliminación';

  @override
  String activitiesDeleteConfirm(String title) {
    return '¿Eliminar la actividad \"$title\"? Esta acción no se puede deshacer.';
  }

  @override
  String get activitiesAttendedMessage => 'Actividad marcada como atendida';

  @override
  String get activitiesRescheduledMessage => 'Actividad reprogramada';

  @override
  String get activitiesCancelledMessage => 'Actividad cancelada';

  @override
  String get activitiesDeletedMessage => 'Actividad eliminada';

  @override
  String get activitiesDatePast => 'La fecha no puede estar en el pasado.';

  @override
  String get activitiesChooseDate => 'Elegir fecha';

  @override
  String get activitiesFormNew => 'Nueva actividad';

  @override
  String get activitiesFormEdit => 'Editar actividad';

  @override
  String get activitiesFormSubtitle =>
      'Programa una tarea para la finca o para un cliente.';

  @override
  String get activitiesTitleLabel => 'Título';

  @override
  String get activitiesDateLabel => 'Fecha';

  @override
  String get activitiesPriorityLabel => 'Prioridad';

  @override
  String get activitiesClientLabel => 'Cliente';

  @override
  String get activitiesSelect => 'Seleccionar';

  @override
  String get activitiesNoClients =>
      'Aún no tienes clientes activos. Un ganadero debe aceptar tu solicitud antes de que puedas programarle actividades.';

  @override
  String get activitiesSave => 'Guardar';

  @override
  String get activitiesSaveError => 'No se pudo guardar la actividad.';

  @override
  String get activitiesSaved => 'Actividad guardada';

  @override
  String get activitiesSavedOffline =>
      'Guardada en este dispositivo. Se sincronizará cuando vuelvas a tener conexión.';

  @override
  String get remindersTitle => 'Recordatorios de actividades';

  @override
  String get remindersSubtitle =>
      'Una notificación a las 8:00 el día de cada actividad pendiente.';

  @override
  String get remindersBlocked =>
      'Las notificaciones están desactivadas para AniTec en este dispositivo, por lo que los recordatorios no aparecerán. Tus actividades siguen guardadas.';

  @override
  String get remindersEnable => 'Activar notificaciones';

  @override
  String get remindersChannelName => 'Recordatorios de actividades';

  @override
  String get remindersChannelDescription =>
      'Recordatorios de las actividades de hoy.';

  @override
  String remindersText(String type, String priority) {
    return 'Hoy · $type · prioridad $priority';
  }

  @override
  String get consentMoreTitle => 'Veterinarios';

  @override
  String get consentTitle => 'Acceso de veterinarios';

  @override
  String get consentSubtitle =>
      'Decide qué veterinarios pueden ver y registrar datos de tus animales.';

  @override
  String get consentEmpty => 'Ningún veterinario ha pedido acceso todavía.';

  @override
  String get consentSectionPending => 'Solicitudes';

  @override
  String get consentSectionActive => 'Con acceso';

  @override
  String get consentSectionClosed => 'Cerradas';

  @override
  String consentRequestedOn(String date) {
    return 'Solicitado el $date';
  }

  @override
  String get consentAccept => 'Aceptar';

  @override
  String get consentReject => 'Rechazar';

  @override
  String get consentRevoke => 'Revocar acceso';

  @override
  String consentRevokeConfirm(String name) {
    return '¿Revocar el acceso de $name? Dejará de ver y registrar datos de tus animales. Lo que registró antes se conserva.';
  }

  @override
  String get consentAcceptedMessage => 'Solicitud aceptada';

  @override
  String get consentRejectedMessage => 'Solicitud rechazada';

  @override
  String get consentRevokedMessage => 'Acceso revocado';

  @override
  String get consentStatusPending => 'Pendiente';

  @override
  String get consentStatusAccepted => 'Con acceso';

  @override
  String get consentStatusRejected => 'Rechazada';

  @override
  String get consentStatusRevoked => 'Revocado';

  @override
  String get consentStatusClosed => 'Cerrada';

  @override
  String get veterinaryHomeSubtitle =>
      'Un resumen de tus clientes y sus animales.';

  @override
  String get veterinaryRequestAccess => 'Solicitar acceso';

  @override
  String get veterinaryReviewRecords => 'Revisar registros';

  @override
  String get veterinarySelectClient => 'Cliente';

  @override
  String get veterinaryAllClients => 'Todos los clientes';

  @override
  String get veterinaryMetricClients => 'Clientes';

  @override
  String get veterinaryMetricAttention => 'Requieren atención';

  @override
  String get veterinaryMetricRecords => 'Registros clínicos';

  @override
  String get veterinaryMetricFollowUps => 'Seguimientos pendientes';

  @override
  String get veterinaryMetricUpcoming => 'Actividades próximas';

  @override
  String get veterinaryOverviewTitle => 'Tus clientes';

  @override
  String get veterinaryViewAll => 'Ver todos';

  @override
  String get veterinaryClientsTitle => 'Clientes';

  @override
  String get veterinaryClientsSubtitle => 'Ganaderos cuyos animales atiendes.';

  @override
  String get veterinaryClientsEmpty =>
      'Aún no tienes clientes. Pide acceso a un ganadero para comenzar.';

  @override
  String get veterinaryAddClientSubtitle =>
      'Pide acceso a un ganadero para ver sus fincas y animales. Él decide si acepta.';

  @override
  String get veterinarySearchRanchers => 'Buscar por nombre o usuario';

  @override
  String get veterinaryNoRanchers => 'No hay ganaderos a quienes pedir acceso.';

  @override
  String get veterinaryRequestSent =>
      'Solicitud enviada. Verás sus datos cuando la acepte.';

  @override
  String get veterinaryWaitingAcceptance => 'Esperando que el ganadero acepte.';

  @override
  String get veterinaryRequestClosed => 'El ganadero no concedió el acceso.';

  @override
  String get veterinaryWithdrawRequest => 'Retirar solicitud';

  @override
  String veterinaryConfirmWithdraw(String name) {
    return '¿Retirar tu solicitud a $name?';
  }

  @override
  String get veterinaryRemoveClient => 'Quitar cliente';

  @override
  String veterinaryConfirmRemove(String name) {
    return '¿Quitar a $name de tus clientes? Dejarás de ver sus fincas, animales y registros.';
  }

  @override
  String get veterinaryNoAlerts => 'Sin alertas';

  @override
  String get veterinaryNoFarms => 'Sin fincas';

  @override
  String get veterinaryViewPatients => 'Ver pacientes';

  @override
  String veterinaryFarmsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fincas',
      one: '1 finca',
    );
    return '$_temp0';
  }

  @override
  String veterinaryAnimalsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animales',
      one: '1 animal',
    );
    return '$_temp0';
  }

  @override
  String veterinaryAlertsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alertas',
      one: '1 alerta',
    );
    return '$_temp0';
  }

  @override
  String veterinarySpeciesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count especies',
      one: '1 especie',
    );
    return '$_temp0';
  }

  @override
  String veterinaryRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
    );
    return '$_temp0';
  }

  @override
  String veterinaryFollowUpsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seguimientos',
      one: '1 seguimiento',
    );
    return '$_temp0';
  }

  @override
  String veterinaryRanchersFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ganaderos encontrados',
      one: '1 ganadero encontrado',
    );
    return '$_temp0';
  }

  @override
  String get veterinaryPatientsPickClient =>
      'Agrega un cliente para ver sus pacientes.';

  @override
  String veterinaryPatientsContext(String farms, String animals) {
    return '$farms · $animals en vista';
  }

  @override
  String get veterinaryPatientsEmpty => 'Ningún paciente coincide.';

  @override
  String get veterinarySearchPatients => 'Buscar por nombre, arete o raza';

  @override
  String get veterinaryViewHistory => 'Ver historial';

  @override
  String get veterinaryHistoryTitle => 'Historial clínico';

  @override
  String get veterinaryHistoryRecordsTitle => 'Registros sanitarios';

  @override
  String get veterinaryHistoryEmpty =>
      'Este animal aún no tiene registros sanitarios.';

  @override
  String get veterinaryHistoryActivitiesTitle => 'Actividades del cliente';

  @override
  String get veterinaryHistoryActivitiesEmpty =>
      'No hay actividades programadas para este cliente.';

  @override
  String get veterinaryHistoryNewRecord => 'Nuevo registro';

  @override
  String get veterinaryHistoryNewActivity => 'Nueva actividad';

  @override
  String get veterinaryHistoryNotFound => 'Este animal no está disponible.';

  @override
  String veterinaryWeightKg(String weight) {
    return '$weight kg';
  }

  @override
  String get veterinaryAnimalStatusHealthy => 'Saludable';

  @override
  String get veterinaryAnimalStatusObservation => 'En observación';

  @override
  String get veterinaryAnimalStatusInTreatment => 'En tratamiento';

  @override
  String get veterinaryAnimalStatusSold => 'Vendido';

  @override
  String get veterinaryAnimalStatusArchived => 'Archivado';

  @override
  String get financialNavTitle => 'Finanzas';

  @override
  String get financialTitle => 'Gestión financiera';

  @override
  String get financialSubtitle => 'Ingresos, egresos y rentabilidad.';

  @override
  String get financialNew => 'Nuevo movimiento';

  @override
  String get financialEmpty => 'No hay movimientos financieros registrados.';

  @override
  String get financialEmptyFiltered =>
      'Ningún movimiento coincide con los filtros.';

  @override
  String get financialIncome => 'Ingresos';

  @override
  String get financialExpenses => 'Egresos';

  @override
  String get financialBalance => 'Balance';

  @override
  String get financialSummaryFiltered => 'Totales de los movimientos filtrados';

  @override
  String get financialType => 'Tipo';

  @override
  String get financialCategory => 'Categoría';

  @override
  String get financialAmount => 'Monto';

  @override
  String get financialDate => 'Fecha';

  @override
  String get financialDescription => 'Descripción';

  @override
  String get financialDescriptionHint =>
      'Detalle, comprobante o motivo del movimiento';

  @override
  String get financialDetail => 'Detalle';

  @override
  String get financialDetailTitle => 'Detalle del movimiento';

  @override
  String get financialConfirmDeleteTitle => 'Confirmar eliminación';

  @override
  String get financialConfirmDelete => '¿Deseas eliminar este movimiento?';

  @override
  String get financialFormNew => 'Registrar movimiento';

  @override
  String get financialFormEdit => 'Editar movimiento';

  @override
  String get financialFormSubtitle =>
      'Registra ingresos o egresos para mantener actualizado el balance de producción.';

  @override
  String get financialAmountInvalid =>
      'Ingresa un monto mayor que 0 con hasta dos decimales.';

  @override
  String get financialTypeIncome => 'Ingreso';

  @override
  String get financialTypeExpense => 'Egreso';

  @override
  String get financialCategoryMilk => 'Venta de leche';

  @override
  String get financialCategoryLivestock => 'Venta de ganado';

  @override
  String get financialCategoryFeed => 'Alimento';

  @override
  String get financialCategoryVeterinary => 'Veterinaria';

  @override
  String get financialCategoryTransport => 'Transporte';

  @override
  String get financialCategoryOther => 'Otros';

  @override
  String get financialEdit => 'Editar';

  @override
  String get financialDelete => 'Eliminar';

  @override
  String get financialSave => 'Guardar';

  @override
  String get financialClose => 'Cerrar';

  @override
  String get financialFilterTitle => 'Filtros';

  @override
  String get financialFilterAll => 'Todos';

  @override
  String get financialFilterDates => 'Rango de fechas';

  @override
  String financialFilterRange(String from, String to) {
    return '$from a $to';
  }

  @override
  String get financialFilterClear => 'Quitar filtros';

  @override
  String financialCurrencyAmount(String amount) {
    return 'S/ $amount';
  }

  @override
  String get financialSavedOffline =>
      'Sin conexión: el movimiento se guardó en el dispositivo y se enviará después.';

  @override
  String get analyticsNavTitle => 'Analítica';

  @override
  String get analyticsTitle => 'Analítica';

  @override
  String get analyticsSubtitle => 'Indicadores y trazabilidad.';

  @override
  String get analyticsAnimals => 'Animales registrados';

  @override
  String get analyticsAlerts => 'Alertas sanitarias';

  @override
  String get analyticsRecords => 'Registros sanitarios';

  @override
  String get analyticsClients => 'Clientes asignados';

  @override
  String get analyticsPatients => 'Pacientes monitoreados';

  @override
  String analyticsActiveFarms(int count) {
    return '$count fincas activas';
  }

  @override
  String analyticsHealthyCount(int count) {
    return '$count saludables';
  }

  @override
  String analyticsBalance(String amount) {
    return 'Balance $amount';
  }

  @override
  String analyticsFarmsFollowed(int count) {
    return '$count fincas bajo seguimiento';
  }

  @override
  String analyticsNeedAttention(int count) {
    return '$count requieren atención';
  }

  @override
  String analyticsPendingFollowUps(int count) {
    return '$count seguimientos pendientes';
  }

  @override
  String get analyticsChipProduction => 'Producción';

  @override
  String get analyticsChipHealth => 'Sanidad';

  @override
  String get analyticsChipClients => 'Clientes';

  @override
  String get analyticsChipFinance => 'Finanzas';

  @override
  String get analyticsChipActivities => 'Actividades';

  @override
  String get analyticsHerdStatus => 'Estado del hato';

  @override
  String get analyticsRecordsByType => 'Registros por tipo';

  @override
  String get analyticsAnimalsBySpecies => 'Animales por especie';

  @override
  String get analyticsRecordsOverTime => 'Registros sanitarios en el tiempo';

  @override
  String get analyticsFinances => 'Ingresos y egresos';

  @override
  String get analyticsVisitsByHerd => 'Atenciones sanitarias por finca';

  @override
  String get analyticsActivitiesByStatus => 'Actividades por estado';

  @override
  String get analyticsKindOther => 'Otros';

  @override
  String get analyticsNoData => 'Aún no hay datos.';

  @override
  String get analyticsStatusHealthy => 'Saludable';

  @override
  String get analyticsStatusObservation => 'En observación';

  @override
  String get analyticsStatusInTreatment => 'En tratamiento';

  @override
  String analyticsChartSummary(String title, String values) {
    return '$title: $values';
  }

  @override
  String get devicesNavTitle => 'Dispositivos IoT';

  @override
  String get devicesTitle => 'Dispositivos IoT';

  @override
  String get devicesSubtitle =>
      'Lecturas básicas de sensores vinculados a fincas o animales.';

  @override
  String get devicesNew => 'Agregar dispositivo';

  @override
  String get devicesEmpty =>
      'No hay dispositivos vinculados a tus fincas o animales.';

  @override
  String get devicesSerial => 'Número de serie';

  @override
  String get devicesLocation => 'Ubicación';

  @override
  String devicesLocationFarm(String name) {
    return 'Finca: $name';
  }

  @override
  String devicesLocationAnimal(String name) {
    return 'Animal: $name';
  }

  @override
  String get devicesUnassigned => 'Sin asignar';

  @override
  String get devicesReadings => 'Lecturas';

  @override
  String devicesReadingsCount(int count) {
    return '$count registradas';
  }

  @override
  String get devicesLatest => 'Última';

  @override
  String get devicesNoReadings => 'Sin lecturas';

  @override
  String get devicesLatestReading => 'Última lectura';

  @override
  String get devicesHistory => 'Historial';

  @override
  String get devicesHistoryTitle => 'Historial de lecturas';

  @override
  String get devicesHistoryEmpty =>
      'Este dispositivo aún no ha reportado lecturas.';

  @override
  String get devicesConfirmDeleteTitle => 'Confirmar eliminación';

  @override
  String devicesConfirmDelete(String name) {
    return '¿Eliminar el dispositivo \"$name\"? Esta acción no se puede deshacer.';
  }

  @override
  String get devicesFormNew => 'Agregar dispositivo IoT';

  @override
  String get devicesFormEdit => 'Editar dispositivo IoT';

  @override
  String get devicesFormSubtitle =>
      'Registra el dispositivo y asígnalo a una finca o a un animal.';

  @override
  String get devicesName => 'Nombre';

  @override
  String get devicesNameHint => 'Ej. Collar sensor 01';

  @override
  String get devicesType => 'Tipo';

  @override
  String get devicesSerialHint => 'Ej. IOT-ANI-001';

  @override
  String get devicesStatus => 'Estado';

  @override
  String get devicesAssignTo => 'Asignar a';

  @override
  String get devicesFarm => 'Finca';

  @override
  String get devicesAnimal => 'Animal';

  @override
  String get devicesSelect => 'Seleccionar';

  @override
  String get devicesTypeScale => 'Balanza';

  @override
  String get devicesTypeCollar => 'Collar inteligente';

  @override
  String get devicesTypeEarTag => 'Arete de identificación';

  @override
  String get devicesTypeThermalCamera => 'Cámara térmica';

  @override
  String get devicesTypeWeatherStation => 'Estación meteorológica';

  @override
  String get devicesTypeEnvironmental => 'Sensor ambiental';

  @override
  String get devicesStatusOnline => 'En línea';

  @override
  String get devicesStatusMaintenance => 'Mantenimiento';

  @override
  String get devicesStatusOffline => 'Fuera de línea';

  @override
  String get devicesMetricWeight => 'Peso';

  @override
  String get devicesMetricTemperature => 'Temperatura';

  @override
  String get devicesMetricHumidity => 'Humedad';

  @override
  String get devicesMetricHeartRate => 'Frecuencia cardíaca';

  @override
  String get devicesEdit => 'Editar';

  @override
  String get devicesDelete => 'Eliminar';

  @override
  String get devicesSave => 'Guardar';

  @override
  String get devicesCancel => 'Cancelar';

  @override
  String get subscriptionsTitle => 'Suscripciones';

  @override
  String get subscriptionsCurrent => 'Plan actual';

  @override
  String get subscriptionsNone =>
      'Aún no tienes un plan activo. Elige uno abajo.';

  @override
  String get subscriptionsUnknownPlan => 'Plan activo';

  @override
  String subscriptionsSince(String date) {
    return 'Desde $date';
  }

  @override
  String get subscriptionsStatusActive => 'Activo';

  @override
  String get subscriptionsPlans => 'Planes disponibles';

  @override
  String get subscriptionsPlansEmpty => 'No hay planes disponibles por ahora.';

  @override
  String subscriptionsPriceMonth(String price) {
    return '$price al mes';
  }

  @override
  String subscriptionsAnimalsLimit(int count) {
    return 'Límite de animales: $count';
  }

  @override
  String get subscriptionsCurrentPlanTag => 'Tu plan actual';

  @override
  String get subscriptionsSubscribe => 'Suscribirme';

  @override
  String get subscriptionsSwitch => 'Cambiar a este plan';

  @override
  String get subscriptionsCheckoutNote =>
      'Pagarás en la página segura de Stripe, en tu navegador. Después vuelves a AniTec.';

  @override
  String get subscriptionsNoBrowser =>
      'No hay un navegador disponible para completar el pago.';

  @override
  String get subscriptionsPayments => 'Historial de pagos';

  @override
  String get subscriptionsPaymentsEmpty => 'Aún no hay pagos.';

  @override
  String get subscriptionsPaymentPaid => 'Pagado';

  @override
  String get subscriptionsPaymentPending => 'Pendiente';

  @override
  String get subscriptionsPaymentFailed => 'Fallido';

  @override
  String get subscriptionsPaymentRefunded => 'Reembolsado';

  @override
  String get subscriptionsPaymentOther => 'No completado';

  @override
  String get subscriptionsResultTitle => 'Suscripción';

  @override
  String get subscriptionsResultConfirming => 'Confirmando tu pago…';

  @override
  String get subscriptionsResultSuccess => 'Pago confirmado';

  @override
  String subscriptionsResultSuccessBody(String plan) {
    return 'Tu plan $plan ya está activo.';
  }

  @override
  String get subscriptionsResultSuccessBodyGeneric =>
      'Tu suscripción ya está activa.';

  @override
  String get subscriptionsResultCancelled => 'Pago cancelado';

  @override
  String get subscriptionsResultCancelledBody => 'No se te cobró nada.';

  @override
  String get subscriptionsResultMissing =>
      'No se pudo identificar el pago. Abre Suscripciones para revisar tu plan.';

  @override
  String get subscriptionsResultNotCompleted =>
      'Stripe aún no confirmó este pago. Si ya pagaste, vuelve a intentarlo en un momento.';

  @override
  String get subscriptionsResultRetry => 'Reintentar';

  @override
  String get subscriptionsResultDone => 'Volver a suscripciones';

  @override
  String get scannerTitle => 'Escanear arete';

  @override
  String get scannerHint =>
      'Apunta la cámara al código del arete del animal (QR o código de barras).';

  @override
  String get scannerPermission =>
      'Se necesita la cámara para leer los códigos. También puedes escribir el código abajo.';

  @override
  String get scannerDenied =>
      'Se denegó el acceso a la cámara. Puedes permitirlo o escribir el código abajo.';

  @override
  String get scannerUnavailable =>
      'La cámara no está disponible en este dispositivo. Escribe el código del arete abajo.';

  @override
  String get scannerGrant => 'Permitir cámara';

  @override
  String get scannerFound => 'Animal encontrado';

  @override
  String scannerNotFound(String code) {
    return 'No hay ningún animal con el código \"$code\" en tus registros.';
  }

  @override
  String get scannerOpen => 'Abrir ficha';

  @override
  String get scannerAgain => 'Escanear de nuevo';

  @override
  String get scannerManualTitle => 'O escribe el código';

  @override
  String get scannerManualLabel => 'Código del arete';

  @override
  String get scannerLookup => 'Buscar';

  @override
  String get scannerStatusHealthy => 'Saludable';

  @override
  String get scannerStatusObservation => 'En observación';

  @override
  String get scannerStatusInTreatment => 'En tratamiento';

  @override
  String get scannerStatusSold => 'Vendido';

  @override
  String get scannerStatusArchived => 'Archivado';
}

/// The translations for Spanish Castilian, as used in Latin America and the Caribbean (`es_419`).
class AppLocalizationsEs419 extends AppLocalizationsEs {
  AppLocalizationsEs419() : super('es_419');
}
