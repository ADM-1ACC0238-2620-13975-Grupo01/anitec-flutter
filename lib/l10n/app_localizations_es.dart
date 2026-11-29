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
  String get analyticsChartTable => 'Valores del gráfico';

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
}

/// The translations for Spanish Castilian, as used in Latin America and the Caribbean (`es_419`).
class AppLocalizationsEs419 extends AppLocalizationsEs {
  AppLocalizationsEs419() : super('es_419');
}
