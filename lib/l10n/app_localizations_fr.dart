// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'OverFlow';

  @override
  String get appTagline => 'Abidjan - Protéger - Agir';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonOr => 'ou';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonDemoMode => 'Mode démonstration';

  @override
  String commonUpdatedAt(String time) {
    return 'Mis à jour $time';
  }

  @override
  String get errorNetworkTitle => 'Pas de connexion';

  @override
  String get errorNetworkMessage =>
      'Vérifiez votre connexion internet puis réessayez.';

  @override
  String get errorGenericTitle => 'Une erreur est survenue';

  @override
  String get errorGenericMessage =>
      'Nous n\'avons pas pu charger les données. Réessayez dans un instant.';

  @override
  String get errorNotFound => 'Élément introuvable';

  @override
  String get errorSession => 'Votre session a expiré. Reconnectez-vous.';

  @override
  String get errorUnavailable =>
      'Cette fonction n\'est pas disponible dans cette configuration.';

  @override
  String get offlineBanner =>
      'Hors ligne - affichage des dernières données reçues';

  @override
  String get severityNormal => 'Normal';

  @override
  String get severityVigilance => 'Vigilance';

  @override
  String get severityDanger => 'Danger';

  @override
  String get riskHigh => 'Risque élevé';

  @override
  String get riskMedium => 'Risque moyen';

  @override
  String get riskLow => 'Risque faible';

  @override
  String get trendRising => 'En augmentation';

  @override
  String get trendStable => 'Stable';

  @override
  String get trendFalling => 'En baisse';

  @override
  String get splashHeadline =>
      'Ensemble contre les inondations en Côte d\'Ivoire';

  @override
  String get splashStart => 'Commencer';

  @override
  String get authLoginTitle => 'Connexion';

  @override
  String get authLoginSubtitle =>
      'Heureux de vous retrouver ! Retrouvez les alertes et les informations de votre zone.';

  @override
  String get authPhoneLabel => 'Numéro de téléphone';

  @override
  String get authPhoneHint => '07 00 00 00 00';

  @override
  String get authSendCode => 'Recevoir le code SMS';

  @override
  String get authContinueGoogle => 'Continuer avec Google';

  @override
  String get authNoAccount => 'Pas encore de compte ?';

  @override
  String get authCreateAccount => 'Créer un compte';

  @override
  String get authBannerTitle => 'Ensemble, anticipons les inondations.';

  @override
  String get authBannerSubtitle => 'Abidjan - Protéger - Agir';

  @override
  String get authRegisterTitle => 'Créer un compte';

  @override
  String get authRegisterSubtitle =>
      'Rejoignez OverFlow pour être informé et mieux protéger votre quartier.';

  @override
  String get authFullNameLabel => 'Nom complet';

  @override
  String get authFullNameHint => 'Ex : Koffi Aya Marie';

  @override
  String get authAcceptPrefix => 'J\'accepte les ';

  @override
  String get authTerms => 'conditions d\'utilisation';

  @override
  String get authAnd => ' et la ';

  @override
  String get authPrivacy => 'politique de confidentialité';

  @override
  String get authHaveAccount => 'Déjà un compte ?';

  @override
  String get authSignIn => 'Se connecter';

  @override
  String get authOtpTitle => 'Vérification OTP';

  @override
  String get authOtpSubtitle =>
      'Saisissez le code à 6 chiffres envoyé par SMS au ';

  @override
  String get authOtpCodeLabel => 'Code de vérification';

  @override
  String get authOtpValidity => 'Ce code est valable pendant 5 minutes.';

  @override
  String get authOtpVerify => 'Vérifier le code';

  @override
  String get authOtpChangeNumber => 'Modifier le numéro';

  @override
  String get authOtpNotReceived => 'Vous n\'avez pas reçu le code ?';

  @override
  String get authOtpResendIn => 'Renvoyer le SMS dans ';

  @override
  String get authOtpResend => 'Renvoyer le SMS';

  @override
  String get authOtpResent => 'Un nouveau code a été envoyé.';

  @override
  String get authOtpDemoHint =>
      'Mode démonstration : saisissez n\'importe quel code à 6 chiffres.';

  @override
  String get authLoginDemoHint =>
      'Mode démonstration : compte de test au 07 00 00 00 00.';

  @override
  String get authErrorInvalidPhone =>
      'Numéro invalide. Saisissez les 10 chiffres de votre numéro.';

  @override
  String get authErrorInvalidCode =>
      'Code incorrect. Vérifiez le SMS et réessayez.';

  @override
  String get authErrorExpiredCode =>
      'Ce code a expiré. Demandez un nouveau SMS.';

  @override
  String get authErrorTooMany =>
      'Trop de tentatives. Patientez quelques minutes.';

  @override
  String get authErrorNameRequired => 'Indiquez votre nom complet.';

  @override
  String get authErrorTermsRequired =>
      'Acceptez les conditions pour continuer.';

  @override
  String get authErrorGoogle => 'Connexion Google impossible. Réessayez.';

  @override
  String get authZoneTitle => 'Choisissez votre zone';

  @override
  String get authZoneSubtitle =>
      'Nous vous enverrons les alertes et le niveau d\'eau de cette commune.';

  @override
  String get authZoneConfirm => 'Valider ma zone';

  @override
  String get authZoneSearchHint => 'Rechercher une commune';

  @override
  String get authZoneLocate => 'Utiliser ma position';

  @override
  String authZoneLocated(String commune) {
    return 'Commune détectée : $commune';
  }

  @override
  String get navHome => 'Accueil';

  @override
  String get navMap => 'Carte';

  @override
  String get navAlerts => 'Alertes';

  @override
  String get navReport => 'Signalement';

  @override
  String get navProfile => 'Profil';

  @override
  String get homeSituation => 'Situation actuelle';

  @override
  String get homeNoAlert => 'Aucune alerte dans votre zone';

  @override
  String get homeAlertActive => 'Alerte inondation dans votre zone';

  @override
  String get homeVigilanceActive => 'Vigilance dans votre zone';

  @override
  String get homeRealtimeTitle => 'Niveau d\'eau en temps réel';

  @override
  String get homeSeeAllStations => 'Voir toutes les stations';

  @override
  String get homeZoneStatusTitle => 'Statut de ma zone';

  @override
  String get homeZoneNoFlood => 'Aucune inondation signalée';

  @override
  String get homeZoneVigilance => 'Niveau d\'eau à surveiller';

  @override
  String get homeZoneDanger => 'Inondation en cours';

  @override
  String get homeNoStations => 'Aucune station disponible pour le moment.';

  @override
  String get homeQuickWeather => 'Météo';

  @override
  String get homeQuick3d => 'Vue 3D';

  @override
  String get homeQuickAssistant => 'Assistant';

  @override
  String get homeQuickReport => 'Signaler';

  @override
  String get homeAssistantTitle => 'Une question ? Demandez à l\'assistant';

  @override
  String get homeAssistantSubtitle =>
      'Conseils de sécurité et explication des alertes';

  @override
  String homeOtherAlerts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alertes en cours ailleurs à Abidjan',
      one: '1 alerte en cours ailleurs à Abidjan',
    );
    return '$_temp0';
  }

  @override
  String get stationsTitle => 'Stations de mesure';

  @override
  String get stationsSearchHint => 'Station ou commune';

  @override
  String get stationsFilterAll => 'Toutes';

  @override
  String get stationsFilterMyZone => 'Ma zone';

  @override
  String get stationsEmpty => 'Aucune station ne correspond à votre recherche.';

  @override
  String get stationDetailLevel => 'Niveau d\'eau';

  @override
  String get stationThresholds => 'Seuils d\'alerte';

  @override
  String stationVigilanceThreshold(String value) {
    return 'Vigilance à partir de $value';
  }

  @override
  String stationDangerThreshold(String value) {
    return 'Danger à partir de $value';
  }

  @override
  String get station24h => 'Dernières 24 heures';

  @override
  String get stationInfo => 'Informations';

  @override
  String get stationSensor => 'Capteur';

  @override
  String get stationSensorOnline => 'En ligne';

  @override
  String get stationSensorOffline => 'Hors ligne';

  @override
  String get stationBattery => 'Batterie';

  @override
  String get stationLastUpdate => 'Dernière mesure';

  @override
  String get stationLocation => 'Emplacement';

  @override
  String get stationAboveStreet => 'Eau sur la chaussée';

  @override
  String get stationView3d => 'Voir en 3D';

  @override
  String get stationSeeOnMap => 'Voir sur la carte';

  @override
  String get stationNoHistory => 'Pas encore d\'historique pour cette station.';

  @override
  String get mapSearchHint => 'Rechercher une zone ou une adresse';

  @override
  String get mapLegend => 'Légende';

  @override
  String mapLastUpdate(String time) {
    return 'Dernière mise à jour $time';
  }

  @override
  String get mapZoneStations => 'Stations de la zone';

  @override
  String mapZoneLastFlood(String date) {
    return 'Dernière inondation : $date';
  }

  @override
  String get mapZoneNoStation =>
      'Aucune station dans cette zone pour le moment.';

  @override
  String get mapLocationDenied =>
      'Autorisez la localisation pour vous situer sur la carte.';

  @override
  String get mapLocationError => 'Position indisponible pour le moment.';

  @override
  String get mapNoResult => 'Aucune zone trouvée';

  @override
  String get mapSatellite => 'Satellite';

  @override
  String get mapPlan => 'Plan';

  @override
  String get mapZoomIn => 'Zoomer';

  @override
  String get mapZoomOut => 'Dézoomer';

  @override
  String get mapMyPosition => 'Ma position';

  @override
  String get mapTwin => 'Jumeau numérique 3D';

  @override
  String get alertsHistoryTitle => 'Historique des alertes';

  @override
  String get alertsAwarenessTitle => 'Sensibilisation';

  @override
  String get alertsFilterAll => 'Tous';

  @override
  String get alertsFilterMyZone => 'Ma zone';

  @override
  String get alertsFilterFloods => 'Inondations';

  @override
  String get alertsFilterTips => 'Conseils';

  @override
  String get alertKindFlood => 'Inondation';

  @override
  String get alertKindWarning => 'Alerte';

  @override
  String get alertKindEnded => 'Fin d\'alerte';

  @override
  String get alertsEmpty => 'Aucune alerte pour ce filtre.';

  @override
  String get alertsEmptyZone =>
      'Aucune alerte dans votre zone. Bonne nouvelle !';

  @override
  String get alertsActiveBadge => 'En cours';

  @override
  String get alertScreenFlood => 'Alerte inondation';

  @override
  String get alertScreenWarning => 'Vigilance crue';

  @override
  String get alertScreenEnded => 'Fin d\'alerte';

  @override
  String get alertLevel => 'Niveau d\'eau';

  @override
  String get alertInstructions => 'Consignes';

  @override
  String get alertSeeMap => 'Voir la carte';

  @override
  String get alertExplainAi => 'Comprendre avec l\'assistant';

  @override
  String get alertSeeStation => 'Voir la station';

  @override
  String alertIssuedAt(String date) {
    return 'Émise le $date';
  }

  @override
  String get awarenessEmpty => 'Aucun conseil disponible pour le moment.';

  @override
  String get awarenessKeyPoints => 'À retenir';

  @override
  String get awarenessAskAi => 'Poser une question à l\'assistant';

  @override
  String get reportTabTitle => 'Signalement';

  @override
  String get reportCtaTitle => 'Signaler un problème';

  @override
  String get reportCtaSubtitle =>
      'Caniveau bouché, route inondée... Prévenez les autorités en 1 minute.';

  @override
  String get reportMyReports => 'Mes signalements';

  @override
  String get reportEmpty => 'Vous n\'avez encore envoyé aucun signalement.';

  @override
  String get reportFormTitle => 'Signaler un problème';

  @override
  String get reportPhotoPrompt =>
      'Prenez une capture de la situation actuelle qui augmente le risque d\'inondation';

  @override
  String get reportChangePhoto => 'Changer la photo';

  @override
  String get reportTakePhoto => 'Prendre une photo';

  @override
  String get reportFromGallery => 'Choisir dans la galerie';

  @override
  String get reportRemovePhoto => 'Retirer la photo';

  @override
  String get reportDescription => 'Description';

  @override
  String get reportDescriptionHint =>
      'Décrivez la situation (lieu exact, depuis quand...)';

  @override
  String get reportLocation => 'Localisation';

  @override
  String get reportLocationAuto => 'Localisation automatique';

  @override
  String get reportLocationManual => 'Choisie manuellement';

  @override
  String get reportLocationLocating => 'Recherche de votre position...';

  @override
  String get reportLocationUnavailable =>
      'Position indisponible, choisissez la commune';

  @override
  String get reportModify => 'Modifier';

  @override
  String get reportType => 'Type de problème';

  @override
  String get reportTypeBlockedDrain => 'Caniveau bouché';

  @override
  String get reportTypeFloodedRoad => 'Route inondée';

  @override
  String get reportTypeOther => 'Autre';

  @override
  String get reportSend => 'Envoyer';

  @override
  String get reportSentTitle => 'Signalement envoyé';

  @override
  String get reportSentMessage =>
      'Merci ! Votre signalement a été transmis aux autorités. Suivez son traitement dans Mes signalements.';

  @override
  String get reportTrack => 'Suivre mon signalement';

  @override
  String get reportErrorDescription =>
      'Décrivez la situation en quelques mots.';

  @override
  String get reportErrorPhoto =>
      'Impossible d\'accéder à l\'appareil photo ou à la galerie.';

  @override
  String get reportStatusSent => 'Envoyé';

  @override
  String get reportStatusInReview => 'En cours d\'examen';

  @override
  String get reportStatusInProgress => 'Intervention en cours';

  @override
  String get reportStatusResolved => 'Résolu';

  @override
  String get reportStatusRejected => 'Non retenu';

  @override
  String get reportDetailTitle => 'Suivi du signalement';

  @override
  String get reportDetailHistory => 'Historique';

  @override
  String get reportPickCommune => 'Choisir la commune';

  @override
  String get weatherTitle => 'Météo';

  @override
  String get weatherToday => 'Aujourd\'hui';

  @override
  String weatherConfidence(int pct) {
    return 'Indice de confiance : $pct%';
  }

  @override
  String get weatherForecast5 => 'Prévisions sur 5 jours';

  @override
  String get weatherClear => 'Ensoleillé';

  @override
  String get weatherPartlyCloudy => 'Éclaircies';

  @override
  String get weatherCloudy => 'Nuageux';

  @override
  String get weatherDrizzle => 'Bruine';

  @override
  String get weatherRain => 'Pluie modérée';

  @override
  String get weatherHeavyRain => 'Fortes pluies';

  @override
  String get weatherStorm => 'Orages';

  @override
  String get weatherRainAdvice =>
      'Pluies attendues : évitez les bas-fonds et suivez les alertes de votre zone.';

  @override
  String get profileTitle => 'Mon profil';

  @override
  String get profilePersonalInfo => 'Informations personnelles';

  @override
  String get profileZone => 'Ma zone d\'habitation';

  @override
  String get profileSettings => 'Paramètres';

  @override
  String get profileHelp => 'Aide et support';

  @override
  String get profileLogout => 'Déconnexion';

  @override
  String get profileLogoutConfirmTitle => 'Se déconnecter ?';

  @override
  String get profileLogoutConfirmMessage =>
      'Vous ne recevrez plus les alertes sur cet appareil tant que vous serez déconnecté.';

  @override
  String get profileNoEmail => 'Aucun e-mail renseigné';

  @override
  String get profileNoZone => 'Aucune zone choisie';

  @override
  String get profileEmailLabel => 'Adresse e-mail';

  @override
  String get profileEmailHint => 'exemple@mail.com';

  @override
  String get profileSaved => 'Modifications enregistrées';

  @override
  String get profileInvalidEmail => 'Adresse e-mail invalide';

  @override
  String profileZoneUpdated(String commune) {
    return 'Zone mise à jour : $commune';
  }

  @override
  String get profilePhoneReadonly =>
      'Le numéro sert à la connexion et ne peut pas être modifié ici.';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsPushAlerts => 'Alertes push';

  @override
  String get settingsPushAlertsDesc => 'Recevoir les alertes de ma zone';

  @override
  String get settingsVigilance => 'Alertes de vigilance';

  @override
  String get settingsVigilanceDesc => 'Être prévenu dès le niveau Vigilance';

  @override
  String get settingsAllZones => 'Toutes les communes';

  @override
  String get settingsAllZonesDesc =>
      'Recevoir aussi les alertes des autres communes';

  @override
  String get settingsSms => 'Alertes par SMS';

  @override
  String get settingsSmsDesc => 'En complément des notifications';

  @override
  String get settingsTestAlert => 'Recevoir une alerte de test';

  @override
  String get settingsTestAlertSent =>
      'Alerte de test demandée. Elle arrive dans quelques secondes.';

  @override
  String get settingsData => 'Données';

  @override
  String get settingsDataSource => 'Source des données';

  @override
  String get settingsDataMock => 'Démonstration';

  @override
  String get settingsDataLive => 'Serveur Overflow';

  @override
  String get settingsLanguage => 'Langue des consignes';

  @override
  String get settingsLanguageValue => 'Français';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsTerms => 'Conditions d\'utilisation';

  @override
  String get helpTitle => 'Aide et support';

  @override
  String get helpEmergency => 'Numéros d\'urgence';

  @override
  String get helpFirefighters => 'Sapeurs-pompiers';

  @override
  String get helpSamu => 'SAMU';

  @override
  String get helpPolice => 'Police secours';

  @override
  String get helpCall => 'Appeler';

  @override
  String get helpFaq => 'Questions fréquentes';

  @override
  String get helpQ1 => 'D\'où viennent les niveaux d\'eau ?';

  @override
  String get helpA1 =>
      'Des capteurs à ultrasons installés dans des boîtiers sur les lampadaires mesurent la hauteur d\'eau des caniveaux et des bas-fonds, toutes les quelques minutes.';

  @override
  String get helpQ2 => 'Que signifient Normal, Vigilance et Danger ?';

  @override
  String get helpA2 =>
      'Normal : l\'eau s\'écoule bien. Vigilance : le niveau monte, restez attentifs. Danger : l\'eau déborde ou va déborder, suivez les consignes.';

  @override
  String get helpQ3 => 'Comment recevoir les alertes ?';

  @override
  String get helpA3 =>
      'Choisissez votre zone d\'habitation dans le profil et activez les notifications dans les paramètres. Les alertes sont aussi envoyées par SMS et les sirènes se déclenchent sur le terrain.';

  @override
  String get helpQ4 => 'Que deviennent mes signalements ?';

  @override
  String get helpA4 =>
      'Ils sont transmis aux services techniques de votre mairie. Vous suivez leur traitement dans l\'onglet Signalement.';

  @override
  String get helpAbout =>
      'Overflow est développé par l\'équipe Overflow Minds (ESATIC) pour la prévention et la gestion des risques d\'inondation en Côte d\'Ivoire.';

  @override
  String get termsTitle => 'Conditions d\'utilisation';

  @override
  String get termsBody =>
      'Overflow fournit des informations sur le niveau d\'eau mesuré par des capteurs et des alertes émises par les autorités. Ces informations sont données à titre indicatif et ne remplacent pas les consignes officielles.\n\nVos données (nom, numéro de téléphone, zone suivie, signalements et photos) servent uniquement à vous envoyer des alertes et à traiter vos signalements. Elles ne sont pas revendues.\n\nVotre position n\'est utilisée que lorsque vous la demandez (carte, signalement). Vous pouvez supprimer votre compte à tout moment en contactant l\'équipe Overflow.';

  @override
  String get assistantTitle => 'Assistant Overflow';

  @override
  String get assistantSubtitleAi => 'Propulsé par Gemini';

  @override
  String get assistantSubtitleOffline => 'Mode hors ligne : réponses préparées';

  @override
  String get assistantWelcome =>
      'Bonjour ! Je peux vous donner des conseils de sécurité ou vous expliquer une alerte. Que voulez-vous savoir ?';

  @override
  String get assistantInputHint => 'Écrivez votre question...';

  @override
  String get assistantSuggest1 => 'Que faire en cas d\'alerte ?';

  @override
  String get assistantSuggest2 => 'Comment préparer un kit d\'urgence ?';

  @override
  String get assistantSuggest3 => 'Que signifie le niveau Vigilance ?';

  @override
  String get assistantSuggestExplain => 'Explique-moi cette alerte';

  @override
  String get assistantError =>
      'Réponse impossible pour le moment. Touchez pour réessayer.';

  @override
  String get assistantDisclaimer =>
      'Les conseils de l\'assistant ne remplacent pas les consignes des autorités.';

  @override
  String get assistantSend => 'Envoyer';

  @override
  String get twinTitle => 'Jumeau numérique 3D';

  @override
  String get notifChannelName => 'Alertes inondation';

  @override
  String get notifChannelDesc => 'Alertes de niveau d\'eau de votre zone';

  @override
  String get emergencySos => 'SOS';

  @override
  String get emergencyTitle => 'Besoin d\'aide ?';

  @override
  String get emergencySubtitle =>
      'Appelez directement les secours. Les numéros d\'urgence sont gratuits.';

  @override
  String get emergencySendSos => 'Envoyer un SOS avec ma position';

  @override
  String get emergencySosHint =>
      'Votre position est transmise aux autorités qui supervisent les inondations.';

  @override
  String emergencySosSent(String ref) {
    return 'SOS reçu (réf. $ref)';
  }

  @override
  String get emergencySosSentDetail =>
      'Les autorités ont votre position. Si votre vie est en danger, appelez aussi les sapeurs-pompiers.';

  @override
  String get emergencySosOffline =>
      'Pas de connexion : le SOS n\'est pas parti. Appelez directement un numéro ci-dessous.';

  @override
  String get emergencyCallTitle => 'Appeler les secours';

  @override
  String emergencyCallSemantics(String name, String number) {
    return 'Appeler $name au $number';
  }

  @override
  String get emergencyShareSms => 'Partager ma position par SMS';

  @override
  String emergencySmsBody(String commune, String location) {
    return 'URGENCE inondation. J\'ai besoin d\'aide à $commune.$location (envoyé depuis Overflow)';
  }

  @override
  String emergencySmsNear(String address) {
    return 'Je suis vers : $address.';
  }

  @override
  String emergencyCallError(String number) {
    return 'Impossible d\'ouvrir le téléphone. Composez le $number.';
  }

  @override
  String get emergencyLaunchError => 'Impossible d\'ouvrir l\'application SMS.';

  @override
  String get emergencyCallButton => 'Appeler les secours';

  @override
  String get emergencyBannerTitle => 'Vous êtes dans une zone inondée ?';

  @override
  String get emergencyBannerSubtitle =>
      'Appelez les secours ou envoyez un SOS en un geste.';

  @override
  String get voiceListen => 'Écouter les consignes de sécurité';

  @override
  String get voiceStop => 'Arrêter la lecture';

  @override
  String get voiceUnavailable =>
      'La lecture vocale n\'est pas disponible sur ce téléphone.';

  @override
  String get voiceGuidance =>
      'Attention. Votre zone est en alerte inondation. Voici les consignes de sécurité. Un : montez immédiatement en hauteur, à l\'étage ou sur un point élevé, et restez-y. Deux : ne traversez jamais une rue inondée, ni à pied, ni en voiture, ni à moto. Trente centimètres d\'eau suffisent à emporter une voiture. Trois : coupez l\'électricité et le gaz, si vous pouvez le faire sans danger. Quatre : éloignez-vous des caniveaux, des ravins, des talus et des murs fragilisés. Cinq : mettez les enfants, les personnes âgées et vos documents importants à l\'abri. Six : gardez votre téléphone chargé et suivez les consignes des autorités. En cas de danger immédiat, appelez les sapeurs-pompiers au 1 8 0. Pour envoyer votre position aux secours, appuyez sur le bouton SOS.';

  @override
  String get mapYouAreHere => 'Vous êtes ici';

  @override
  String get mapFindingAddress => 'Recherche de l\'adresse…';

  @override
  String mapAccuracy(int meters) {
    return 'précision ± $meters m';
  }

  @override
  String get mapEmergency => 'Urgence';

  @override
  String levelCardSemantics(
    String overline,
    String title,
    int level,
    String threshold,
    String place,
    String updated,
  ) {
    return '$overline. $title. Niveau de l\'eau : $level centimètres. $threshold. $place. $updated.';
  }

  @override
  String get twinComingSoonMessage =>
      'Le jumeau numérique 3D est en cours de préparation. Il arrivera dans une prochaine version.';

  @override
  String get welcomePhotoLabel => 'Le Plateau, Abidjan, vu de la lagune';

  @override
  String get commonComingSoon => 'Bientôt disponible';

  @override
  String get homeQuickSafeRoute => 'Trajet sûr';

  @override
  String get homeQuickShelters => 'Lieux sûrs';

  @override
  String get homeQuickFamily => 'Mes proches';

  @override
  String get homeQuickKit => 'Mon kit';

  @override
  String homeAboveDanger(int cm) {
    return '$cm cm au-dessus du seuil de danger';
  }

  @override
  String homeStationTrend(String station, String trend) {
    return '$station, $trend';
  }

  @override
  String homeThresholdVigilance(int cm) {
    return 'Vigilance $cm cm';
  }

  @override
  String homeThresholdDanger(int cm) {
    return 'Danger $cm cm';
  }

  @override
  String get homeSendSos => 'Envoyer un SOS avec ma position';

  @override
  String get homeCallFirefighters => 'Appelez les sapeurs-pompiers';

  @override
  String get homeListenGuidance => 'Écouter les consignes';

  @override
  String get routeSafeTitle => 'Trajet sûr';

  @override
  String get sheltersTitle => 'Lieux sûrs';

  @override
  String get familyTitle => 'Mes proches';

  @override
  String get kitTitle => 'Mon kit d\'urgence';

  @override
  String get guideTitle => 'Consignes de sécurité';

  @override
  String get floodedStreetsTitle => 'Rues inondées';

  @override
  String get checkAddressTitle => 'Vérifier une adresse';

  @override
  String get myTripsTitle => 'Mes trajets';

  @override
  String get afterFloodTitle => 'Après l\'inondation';

  @override
  String get communityTitle => 'Agir dans mon quartier';

  @override
  String get simpleModeTitle => 'Mode simple';

  @override
  String get mapLegendMedium => 'Moyen';

  @override
  String get mapLegendLow => 'Faible';

  @override
  String get mapAvoidZone => 'Trajet qui évite cette zone';

  @override
  String alertsActiveFlood(String commune) {
    return 'Inondation à $commune';
  }

  @override
  String alertsActiveWarning(String commune) {
    return 'Vigilance à $commune';
  }

  @override
  String alertsSince(String time) {
    return 'Depuis $time';
  }

  @override
  String alertsDayTime(int day, String time) {
    return 'le $day à $time';
  }

  @override
  String get awarenessReportDrain => 'Signaler un caniveau bouché';

  @override
  String alertIssuedOn(String date, String time) {
    return 'Émise le $date à $time';
  }

  @override
  String alertDangerAt(int cm) {
    return 'Danger à $cm cm';
  }

  @override
  String alertVigilanceAt(int cm) {
    return 'Vigilance à $cm cm';
  }

  @override
  String get alertListen => 'Écouter';

  @override
  String get alertUnderstand => 'Comprendre';

  @override
  String get alertStreetQuestion => 'L\'eau est-elle dans votre rue ?';

  @override
  String alertStreetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habitants ont déjà répondu oui.',
      one: '1 habitant a déjà répondu oui.',
      zero: 'Personne n\'a encore répondu oui.',
    );
    return '$_temp0';
  }

  @override
  String get alertStreetThanks => 'Merci, votre réponse aide vos voisins.';

  @override
  String get commonYes => 'Oui';

  @override
  String get commonNo => 'Non';

  @override
  String get stationsGroupDanger => 'En danger';

  @override
  String get stationsGroupVigilance => 'En vigilance';

  @override
  String get stationsGroupNormal => 'Niveau normal';

  @override
  String stationsAllMeasuredAt(String time) {
    return 'Toutes les mesures datent de $time.';
  }

  @override
  String stationTrendTitle(String trend) {
    return 'Niveau d\'eau $trend';
  }

  @override
  String stationBeforeDanger(int cm) {
    return '$cm cm avant le seuil de danger';
  }

  @override
  String stationBeforeVigilance(int cm) {
    return '$cm cm avant le seuil de vigilance';
  }

  @override
  String stationVigilanceLabel(int cm) {
    return 'Vigilance $cm cm';
  }

  @override
  String get stationChartNow => 'Maint.';

  @override
  String stationChartSemantics(int cm) {
    return 'Courbe du niveau d\'eau sur 24 heures, dernière mesure $cm cm';
  }

  @override
  String weatherTodayIn(String commune) {
    return 'Aujourd\'hui, $commune';
  }

  @override
  String get weatherConfidenceLabel => 'Indice de confiance';

  @override
  String weatherFooter(String commune, String time) {
    return '$commune, Abidjan, mis à jour $time';
  }

  @override
  String get reportCommunityTitle => 'Agir dans mon quartier';

  @override
  String get reportCommunitySubtitle =>
      'Curages et nettoyages près de chez vous';

  @override
  String reportPlace(String commune) {
    return '$commune, Abidjan';
  }

  @override
  String get reportBackHome => 'Retour à l\'accueil';

  @override
  String reportPlaceDate(String commune, String date, String time) {
    return '$commune, Abidjan, le $date à $time';
  }

  @override
  String reportDateTime(String date, String time) {
    return '$date à $time';
  }

  @override
  String get reportNextNotify => 'Vous recevrez une notification';

  @override
  String get profileFamilySubtitle => 'Suivre la sécurité de vos proches';

  @override
  String get settingsDisplay => 'Affichage';

  @override
  String get settingsSimpleModeDesc =>
      'Grandes images et voix, presque rien à lire';

  @override
  String get termsCredits => 'Crédits';

  @override
  String get termsCreditsBody =>
      'Photos : RyansWorld (CC BY-SA 3.0, recadrée), djebi abraham philippe (recolorée), Ariel Nathan Ada Mbita et Mat Napo (Unsplash), Fquasie et Esthee2010 (CC BY-SA 4.0, recadrées), Yannick Ikombe (CC0). Cartes : Mapbox, contributeurs OpenStreetMap.';

  @override
  String get kitWaterFood => 'Eau et biscuits pour 2 jours';

  @override
  String get kitTorch => 'Lampe torche et piles';

  @override
  String get kitPowerBank => 'Batterie externe chargée';

  @override
  String get kitIdCopies => 'Copies des pièces d\'identité';

  @override
  String get kitFirstAid => 'Trousse de premiers soins';

  @override
  String get kitMedicine => 'Médicaments habituels';

  @override
  String get kitPaperNumbers => 'Numéros importants sur papier';

  @override
  String get kitHint =>
      'Gardez le sac en hauteur, dans un endroit connu de toute la famille.';

  @override
  String get kitRemindMe => 'Me le rappeler avant les pluies';

  @override
  String get kitReminderPlanned => 'Rappel prévu avant les pluies';

  @override
  String get kitReminderOn =>
      'Nous vous le rappellerons en mars, avant la saison des pluies.';

  @override
  String get kitReminderOff => 'Rappel annulé.';

  @override
  String get kitReminderBody =>
      'La saison des pluies approche : vérifiez votre kit d\'urgence.';

  @override
  String get kitOffline => 'Votre liste reste disponible sans internet.';

  @override
  String kitProgressSemantics(int done, int total) {
    return '$done objets prêts sur $total';
  }

  @override
  String get guideFrench => 'Français';

  @override
  String get guideDioula => 'Dioula';

  @override
  String get guideBaoule => 'Baoulé';

  @override
  String get guideLangSoon =>
      'Les consignes en dioula et en baoulé seront bientôt disponibles.';

  @override
  String get guideStep1 => 'Montez en hauteur';

  @override
  String get guideStep1Detail =>
      'Rejoignez un étage ou un point élevé et restez-y jusqu\'à ce que l\'eau baisse.';

  @override
  String get guideStep2 => 'Ne traversez jamais une rue inondée';

  @override
  String get guideStep2Detail =>
      'Trente centimètres d\'eau qui coule suffisent à emporter une voiture.';

  @override
  String get guideStep3 => 'Coupez l\'électricité et le gaz';

  @override
  String get guideStep3Detail =>
      'Si vous pouvez le faire sans toucher l\'eau, coupez le courant au compteur.';

  @override
  String get guideStep4 => 'Éloignez-vous des caniveaux';

  @override
  String get guideStep4Detail =>
      'Le courant y est très fort, et les ravins et les murs fragilisés peuvent céder.';

  @override
  String get guideStep5 => 'Mettez les vôtres à l\'abri';

  @override
  String get guideStep5Detail =>
      'Les enfants, les personnes âgées et les documents importants passent en premier.';

  @override
  String get guideStep6 => 'Gardez votre téléphone chargé';

  @override
  String get guideStep6Detail =>
      'Économisez la batterie pour appeler les secours et recevoir les alertes.';

  @override
  String get guidePrevious => 'Consigne précédente';

  @override
  String get guideNext => 'Consigne suivante';

  @override
  String get guidePause => 'Mettre en pause';

  @override
  String get guidePlay => 'Écouter';

  @override
  String guideProgress(int current, int total) {
    return 'Consigne $current sur $total';
  }

  @override
  String get routeMyPosition => 'Ma position';

  @override
  String get routeLocating => 'Recherche de votre position…';

  @override
  String get routeComputing => 'Calcul d\'un trajet sans eau…';

  @override
  String get routeFrom => 'Départ';

  @override
  String get routeTo => 'Arrivée';

  @override
  String get routeChange => 'Changer';

  @override
  String get routeSearchHint => 'Rue, quartier ou lieu';

  @override
  String get routeNoResult => 'Aucune adresse trouvée.';

  @override
  String get routeWhereTo => 'Où allez-vous ?';

  @override
  String get routeWhereToHint =>
      'Nous calculons un trajet qui évite les rues inondées.';

  @override
  String get routePickTo => 'Choisir l\'arrivée';

  @override
  String get routeNoFlood => 'Aucune rue inondée';

  @override
  String get routeNearFlood => 'Passe près d\'une zone inondée';

  @override
  String routeTitleVia(String via) {
    return 'Passez par $via';
  }

  @override
  String routeTitleTo(String place) {
    return 'Vers $place';
  }

  @override
  String routeFacts(int minutes, String km, String time) {
    return '$minutes min, $km km, vérifié à $time';
  }

  @override
  String routeAvoided(String zone) {
    return '$zone évitée';
  }

  @override
  String routeLevelTrend(String level, String trend) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'rising': 'et ça monte.',
      'falling': 'et ça baisse.',
      'other': 'stable.',
    });
    return '$level, $_temp0';
  }

  @override
  String routeDetour(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Détour de $minutes minutes.',
      one: 'Détour d\'une minute.',
    );
    return '$_temp0';
  }

  @override
  String get routeStart => 'Démarrer';

  @override
  String get routeSave => 'Enregistrer dans mes trajets';

  @override
  String get routeSaved =>
      'Trajet enregistré. Nous vous préviendrons si l\'eau le coupe.';

  @override
  String get routeAlreadySaved => 'Ce trajet est déjà enregistré.';

  @override
  String get routeOpenError =>
      'Impossible d\'ouvrir la navigation sur ce téléphone.';

  @override
  String get routeNotFound =>
      'Aucun trajet sans eau n\'a été trouvé. Restez où vous êtes en hauteur ou rejoignez un lieu sûr.';

  @override
  String get sheltersNearYou => 'Lieux sûrs autour de vous';

  @override
  String get sheltersSubtitle =>
      'Des points hauts où attendre que l\'eau baisse.';

  @override
  String get sheltersEmpty => 'Aucun lieu sûr recensé près de vous.';

  @override
  String sheltersWalk(String distance, int minutes) {
    return '$distance, $minutes min à pied';
  }

  @override
  String get sheltersGoNearest => 'Aller au plus proche';

  @override
  String get sheltersImSafe => 'J\'y suis, prévenir mes proches';

  @override
  String get familyAdd => 'Ajouter un proche';

  @override
  String get familySafeQuestion => 'Tout va bien de votre côté ?';

  @override
  String familySafeHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Prévenez vos $count proches d\'un seul geste.',
      one: 'Prévenez votre proche d\'un seul geste.',
      zero: 'Prévenez vos proches d\'un seul geste.',
    );
    return '$_temp0';
  }

  @override
  String get familyImSafe => 'Je suis en sécurité';

  @override
  String get familyWhere => 'Où en sont-ils ?';

  @override
  String familyStatusSafe(String time) {
    return 'En sécurité, $time';
  }

  @override
  String familyStatusHelp(String time) {
    return 'Demande de l\'aide, $time';
  }

  @override
  String get familyNoAnswer => 'Pas encore de réponse';

  @override
  String get familyPending => 'Invitation envoyée';

  @override
  String get familyEmpty =>
      'Ajoutez vos proches pour les prévenir en un geste et voir le niveau de leur zone.';

  @override
  String get familyNeedHelp => 'J\'ai besoin d\'aide';

  @override
  String get familyPrivacy =>
      'Chaque proche doit accepter votre invitation. Vous voyez le niveau de sa zone, jamais sa position exacte.';

  @override
  String get familySafeSent => 'Vos proches savent que vous êtes en sécurité.';

  @override
  String get familyHelpSent =>
      'Vos proches ont été prévenus que vous avez besoin d\'aide.';

  @override
  String familyCall(String name) {
    return 'Appeler $name';
  }

  @override
  String get familyInviteHint =>
      'Il recevra un SMS pour accepter de partager le niveau de sa zone.';

  @override
  String get familyInviteName => 'Nom';

  @override
  String get familyInviteSend => 'Envoyer l\'invitation';

  @override
  String get familyInviteSent => 'Invitation envoyée.';

  @override
  String get familyInviteInvalid => 'Indiquez un nom et un numéro valide.';

  @override
  String profileFamilyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes suivies',
      one: '1 personne suivie',
      zero: 'Aucun proche suivi',
    );
    return '$_temp0';
  }

  @override
  String get sosSentTitle => 'SOS envoyé';

  @override
  String sosSentAt(String time) {
    return 'à $time';
  }

  @override
  String sosSentPlaceAt(String place, String time) {
    return '$place, à $time';
  }

  @override
  String get sosStepSent => 'Envoyé';

  @override
  String get sosStepReceived => 'Reçu par les autorités';

  @override
  String get sosStepTeam => 'Équipe prévenue';

  @override
  String get sosStepTeamHint => 'Vous serez averti ici';

  @override
  String get sosCall180 => 'Appeler aussi le 180';

  @override
  String get sosBeFound => 'Pour être repéré plus vite';

  @override
  String get sosLight => 'Lampe';

  @override
  String get sosSiren => 'Sirène';

  @override
  String get sosSirenStop => 'Arrêter';

  @override
  String get sosSirenText => 'Au secours ! Je suis ici !';

  @override
  String get sosBattery => 'Batterie';

  @override
  String get sosBatteryTitle => 'Économiser la batterie';

  @override
  String get sosBatteryTip1 => 'Baissez la luminosité de l\'écran.';

  @override
  String get sosBatteryTip2 => 'Activez le mode économie d\'énergie.';

  @override
  String get sosBatteryTip3 =>
      'Fermez les applications inutiles, gardez Overflow ouverte.';

  @override
  String get sosBatteryTip4 =>
      'N\'appelez que les secours et vos proches, en appels courts.';

  @override
  String get sosLightClose => 'Touchez l\'écran pour éteindre la lampe.';

  @override
  String get sosOutOfDanger => 'Je suis hors de danger';
}
