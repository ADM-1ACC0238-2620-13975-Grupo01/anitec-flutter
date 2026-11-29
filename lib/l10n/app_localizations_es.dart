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
}

/// The translations for Spanish Castilian, as used in Latin America and the Caribbean (`es_419`).
class AppLocalizationsEs419 extends AppLocalizationsEs {
  AppLocalizationsEs419() : super('es_419');
}
