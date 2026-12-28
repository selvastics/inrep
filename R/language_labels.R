# UI labels for English (en), German (de), Spanish (es), French (fr) and
# Persian (fa). get_label() falls back to English for keys missing in a language.
#
# The consent and data protection labels are wording aids for templates.
# They do not make a study GDPR compliant: the legal basis, controller,
# retention period and rights must be checked for each study.

# Complete language dictionary for all UI elements (internal use only)
LANGUAGE_DICTIONARY <- list(
  en = list(
    # Basic UI elements
    demo_title = "Demographic Information",
    provide_optional_demographics = "Provide optional demographic information",
    optional_demographics = "Optional demographic information",
    answer_questions_experiences = "Answer questions about your experiences, attitudes, and behaviors",
    complete_interactive_questionnaire = "Complete an interactive questionnaire",
    receive_personalized_feedback = "Receive personalized feedback about your responses",
    response_data_questionnaires = "Response data from questionnaires",
    technical_data = "Technical data (session duration, response times)",
    no_personal_identifiers = "No personal identifiers or contact information",
    during_study_you_will = "During this study, you will:",
    we_may_process_data = "We may process the following categories of data:",
    study_procedures = "Study Procedures",
    categories_of_data = "Categories of Data",
    article_9_gdpr = "Article 9(2)(a) GDPR: Explicit consent for special categories of data (if applicable)",
    article_6_gdpr = "Article 6(1)(a) GDPR: Your consent",
    legitimate_interest = "Article 6(1)(f) GDPR: Legitimate interest (scientific research)",
    objection = "Objection: Object to processing based on legitimate interests",
    rectification = "Rectification: Correct inaccurate data",
    erasure = "Erasure: Request deletion of your data",
    portability = "Portability: Receive your data in a portable format",
    restriction = "Restriction: Limit processing of your data",
    access = "Access: Request information about your data",
    complaint = "Complaint: Lodge a complaint with supervisory authorities",
    welcome_text = "Please provide your demographic details to begin the assessment.",
    start_button = "Start Assessment",
    submit_button = "Submit",
    continue_button = "Continue",
    begin_button = "Begin Assessment",
    restart_button = "Restart",
    save_button = "Download Report",
    select_option = "Select...",

    # Results section
    results_title = "Assessment Results",
    proficiency = "Trait Score",
    precision = "Measurement Precision",
    items_administered = "Items Completed",
    recommendations = "Recommendations",
    assessment_complete = "Assessment Complete",

    # Feedback messages
    feedback_correct = "Correct",
    feedback_incorrect = "Incorrect",
    timeout_message = "Session timed out. Please restart.",
    auto_close_title = "Session will close automatically",
    back_button = "Back",
    complete_button = "Complete",
    page_counter = "Page %d of %d",
    data_saved_message = "Your data has been saved successfully.",
    thank_you_title = "Thank You",
    thank_you_message = "Your responses have been recorded. Thank you for your participation.",
    no_responses_available = "<p>No responses available for analysis.</p>",
    demo_error = "Please complete all required fields.",
    age_error = "Please enter a valid age (1-150).",

    # Consent section
    consent_title = "Research Study Consent",
    consent_purpose_label = "Purpose:",
    consent_privacy_label = "Data Privacy:",
    consent_privacy_text = "Data handling and storage are described in the study's data protection information.",
    consent_voluntary_label = "Voluntary Participation:",
    consent_voluntary_text = "You may withdraw at any time without penalty.",
    consent_checkbox_text = "I have read and understood the information above and consent to participate.",

    # Instructions section
    instructions_title = "Instructions",
    instructions_text = "Please read the instructions carefully before starting the assessment.",
    instructions_read_carefully = "Please read the instructions carefully before starting the assessment.",
    instructions_answer_accurately = "Answer each question as accurately and quickly as possible.",
    instructions_progress_display = "Your progress will be displayed at the top of the screen.",
    instructions_no_right_wrong = "There are no right or wrong answers; please try your best.",
    instructions_click_begin = "Click 'Begin Assessment' when you are ready.",

    # Assessment section
    participant_id = "ID: %s",
    question_progress = "Question %d of %d",
    item_number = "Item %d",
    loading_question = "Loading question...",
    preparing = "Preparing...",
    select_answer = "Select your answer:",

    # Demographics
    age_label = "Age",
    gender_label = "Gender",
    education_label = "Education",
    demographics_optional_info = "Please provide some optional information about yourself. All fields are optional and you may skip any questions you prefer not to answer.",
    demographics_provide_info = "Please provide information about %s",
    enter_age = "Enter your age",
    enter_field = "Enter %s",
    enter_details = "Enter details...",
    please_specify = "Please specify:",
    prefer_not_to_answer = "Prefer not to answer",
    please_select = "Please select...",
    gender_female = "Female",
    gender_male = "Male",
    gender_other = "Other",
    gender_prefer_not = "Prefer not to say",
    education_high_school = "High School",
    education_bachelor = "Bachelor's Degree",
    education_master = "Master's Degree",
    education_doctorate = "Doctorate",
    education_other = "Other",

    
    # Study flow headings
    study_overview = "Study Overview",
    what_to_expect = "What to Expect",
    important_notes = "Important Notes",
    research_details = "Research Details",
    risks_and_benefits = "Risks and Benefits",
    confidentiality = "Confidentiality",
    contact_information = "Contact Information",
    consent_to_participate = "Consent to Participate",
    data_use_and_storage = "Data Use and Storage",
    right_to_withdraw = "Right to Withdraw",
    data_controller = "Data Controller",
    legal_basis_for_processing = "Legal Basis for Processing",
    data_retention = "Data Retention",
    your_rights_under_gdpr = "Your Rights under GDPR",
    data_sharing = "Data Sharing",
    contact_for_data_protection = "Contact for Data Protection",
    study_purpose = "Study Purpose",
    research_methodology = "Research Methodology",
    research_implications = "Research Implications",
    next_steps = "Next Steps",
    additional_resources = "Additional Resources",
    support_and_concerns = "Support and Concerns",

    # Study flow labels
    voluntary_participation = "Voluntary Participation",
    data_protection = "Data Protection",
    technical_requirements = "Technical Requirements",
    principal_investigator = "Principal Investigator",
    institution = "Institution",
    publication = "Publication",
    risks = "Risks",
    benefits = "Benefits",
    address = "Address",
    email = "Email",
    data_protection_officer = "Data Protection Officer",
    supervisory_authority = "Supervisory Authority",

    # Limits of number fields, built-in results page
    number_between = "Please enter a number from %s to %s.",
    number_min = "Please enter a number of at least %s.",
    number_max = "Please enter a number of at most %s.",
    yes = "Yes",
    no = "No",
    adaptive_note = "The assessment will adapt based on your responses.",
    processing_response = "Processing your response... Please wait.",
    response_not_stored = "Your response could not be processed. Please answer this question again.",
    results_summary = "Assessment Summary",
    items_completed = "Items completed:",
    ability_estimate = "Estimated ability:",
    standard_error = "Standard error:",
    domain_coverage = "Domain Coverage",
    item_difficulty_trend = "Item Difficulty Trend",
    item_difficulty = "Difficulty",
    ability_progression = "Ability Progression",
    item_number_axis = "Item Number",
    items_axis = "Items",
    export_results = "Export Your Results",
    download_pdf = "Download PDF Report",
    print_hint = "Use your browser's print dialog to save as PDF (Ctrl+P or Cmd+P)",
    download_dataset = "Download Complete Dataset",
    no_recommendations = "No recommendations available.",
    report_failed = "The report could not be created.",
    table_item = "Item",
    table_response = "Response",
    table_response_label = "Response label",
    table_correct = "Correct answer",
    table_time = "Time (s)"
  ),

  de = list(
    # Basic UI elements
    demo_title = "Demografische Informationen",
    provide_optional_demographics = "Optionale demografische Informationen bereitstellen",
    optional_demographics = "Optionale demografische Informationen",
    answer_questions_experiences = "Beantworten Sie Fragen zu Ihren Erfahrungen, Einstellungen und Verhaltensweisen",
    complete_interactive_questionnaire = "Bearbeiten Sie einen interaktiven Fragebogen",
    receive_personalized_feedback = "Erhalten Sie personalisiertes Feedback zu Ihren Antworten",
    response_data_questionnaires = "Antwortdaten aus Frageb\u00F6gen",
    technical_data = "Technische Daten (Sitzungsdauer, Antwortzeiten)",
    no_personal_identifiers = "Keine direkt identifizierenden Angaben oder Kontaktdaten",
    during_study_you_will = "W\u00E4hrend dieser Studie werden Sie:",
    we_may_process_data = "Wir k\u00F6nnen die folgenden Datenkategorien verarbeiten:",
    study_procedures = "Studienverfahren",
    categories_of_data = "Datenkategorien",
    article_9_gdpr = "Art. 9 Abs. 2 lit. a DSGVO: Ausdr\u00FCckliche Einwilligung f\u00FCr besondere Datenkategorien (falls zutreffend)",
    article_6_gdpr = "Art. 6 Abs. 1 lit. a DSGVO: Ihre Einwilligung",
    legitimate_interest = "Art. 6 Abs. 1 lit. f DSGVO: Berechtigtes Interesse (wissenschaftliche Forschung)",
    objection = "Widerspruch: Der Verarbeitung auf Grundlage berechtigter Interessen widersprechen",
    rectification = "Berichtigung: Ungenaue Daten korrigieren",
    erasure = "L\u00F6schung: L\u00F6schung Ihrer Daten beantragen",
    portability = "\u00DCbertragbarkeit: Ihre Daten in einem \u00FCbertragbaren Format erhalten",
    restriction = "Einschr\u00E4nkung: Verarbeitung Ihrer Daten einschr\u00E4nken",
    access = "Auskunft: Auskunft zu Ihren gespeicherten Daten verlangen",
    complaint = "Beschwerde: Beschwerde bei einer Aufsichtsbeh\u00F6rde einlegen",
    welcome_text = "Bitte geben Sie Ihre demografischen Daten ein, um zu beginnen.",
    start_button = "Beginnen",
    submit_button = "Absenden",
    continue_button = "Weiter",
    begin_button = "Beginnen",
    restart_button = "Neu starten",
    save_button = "Bericht herunterladen",
    select_option = "Ausw\u00E4hlen...",

    # Results section
    results_title = "Ergebnisse",
    proficiency = "Merkmalswert",
    precision = "Messgenauigkeit",
    items_administered = "Bearbeitete Items",
    recommendations = "Empfehlungen",
    assessment_complete = "Abgeschlossen",

    # Feedback messages
    feedback_correct = "Korrekt",
    feedback_incorrect = "Falsch",
    timeout_message = "Sitzung abgelaufen. Bitte neu starten.",
    auto_close_title = "Die Sitzung wird automatisch geschlossen",
    back_button = "Zur\u00FCck",
    complete_button = "Abschlie\u00DFen",
    page_counter = "Seite %d von %d",
    data_saved_message = "Ihre Daten wurden erfolgreich gespeichert.",
    thank_you_title = "Vielen Dank",
    thank_you_message = "Ihre Antworten wurden gespeichert. Vielen Dank f\u00FCr Ihre Teilnahme.",
    no_responses_available = "<p>Keine Antworten zur Auswertung verf\u00FCgbar.</p>",
    demo_error = "Bitte f\u00FCllen Sie alle erforderlichen Felder aus.",
    age_error = "Bitte geben Sie ein g\u00FCltiges Alter ein (1-150).",

    # Consent section
    consent_title = "Einverst\u00E4ndniserkl\u00E4rung zur Forschungsstudie",
    consent_purpose_label = "Zweck:",
    consent_privacy_label = "Datenschutz:",
    consent_privacy_text = "Die Antworten werden gespeichert und gem\u00E4\u00DF den angegebenen Datenschutzinformationen verarbeitet.",
    consent_voluntary_label = "Freiwillige Teilnahme:",
    consent_voluntary_text = "Sie k\u00F6nnen Ihre Teilnahme jederzeit ohne Nachteile beenden.",
    consent_checkbox_text = "Ich habe die obigen Informationen gelesen und verstanden und stimme der Teilnahme zu.",

    # Instructions section
    instructions_title = "Anweisungen",
    instructions_text = "Bitte lesen Sie die Anweisungen sorgf\u00E4ltig durch, bevor Sie beginnen.",
    instructions_read_carefully = "Bitte lesen Sie die Anweisungen sorgf\u00E4ltig durch, bevor Sie beginnen.",
    instructions_answer_accurately = "Beantworten Sie jede Frage so genau und schnell wie m\u00F6glich.",
    instructions_progress_display = "Ihr Fortschritt wird oben auf dem Bildschirm angezeigt.",
    instructions_no_right_wrong = "Es gibt keine richtigen oder falschen Antworten; versuchen Sie Ihr Bestes.",
    instructions_click_begin = "Klicken Sie auf 'Beginnen', wenn Sie bereit sind.",

    # Assessment section
    participant_id = "ID: %s",
    question_progress = "Frage %d von %d",
    item_number = "Item %d",
    loading_question = "Frage wird geladen...",
    preparing = "Wird vorbereitet...",
    select_answer = "W\u00E4hlen Sie Ihre Antwort:",

    # Demographics
    age_label = "Alter",
    gender_label = "Geschlecht",
    education_label = "Bildung",
    demographics_optional_info = "Bitte geben Sie einige optionale Informationen \u00FCber sich selbst an. Alle Felder sind optional und Sie k\u00F6nnen alle Fragen \u00FCberspringen, die Sie lieber nicht beantworten m\u00F6chten.",
    demographics_provide_info = "Bitte geben Sie Informationen \u00FCber %s an",
    enter_age = "Geben Sie Ihr Alter ein",
    enter_field = "Geben Sie %s ein",
    enter_details = "Details eingeben...",
    please_specify = "Bitte angeben:",
    prefer_not_to_answer = "Keine Angabe",
    please_select = "Bitte w\u00E4hlen...",
    gender_female = "Weiblich",
    gender_male = "M\u00E4nnlich",
    gender_other = "Andere",
    gender_prefer_not = "Keine Angabe",
    education_high_school = "Abitur",
    education_bachelor = "Bachelor-Abschluss",
    education_master = "Master-Abschluss",
    education_doctorate = "Promotion",
    education_other = "Andere",

    
    # Study flow headings
    study_overview = "Studien\u00FCbersicht",
    what_to_expect = "Was zu erwarten ist",
    important_notes = "Wichtige Hinweise",
    research_details = "Forschungsdetails",
    risks_and_benefits = "Risiken und Nutzen",
    confidentiality = "Vertraulichkeit",
    contact_information = "Kontaktinformationen",
    consent_to_participate = "Zustimmung zur Teilnahme",
    data_use_and_storage = "Datenverwendung und -speicherung",
    right_to_withdraw = "Widerrufsrecht",
    data_controller = "Verantwortlicher",
    legal_basis_for_processing = "Rechtliche Grundlage f\u00FCr die Verarbeitung",
    data_retention = "Datenaufbewahrung",
    your_rights_under_gdpr = "Ihre Rechte nach DSGVO",
    data_sharing = "Datenweitergabe",
    contact_for_data_protection = "Kontakt f\u00FCr Datenschutz",
    study_purpose = "Studienzweck",
    research_methodology = "Forschungsmethodik",
    research_implications = "Forschungsimplikationen",
    next_steps = "N\u00E4chste Schritte",
    additional_resources = "Zus\u00E4tzliche Ressourcen",
    support_and_concerns = "Unterst\u00FCtzung und Bedenken",

    # Study flow labels
    voluntary_participation = "Freiwillige Teilnahme",
    data_protection = "Datenschutz",
    technical_requirements = "Technische Anforderungen",
    principal_investigator = "Studienleitung",
    institution = "Institution",
    publication = "Ver\u00F6ffentlichung",
    risks = "Risiken",
    benefits = "Nutzen",
    address = "Adresse",
    email = "E-Mail",
    data_protection_officer = "Datenschutzbeauftragter",
    supervisory_authority = "Aufsichtsbeh\u00F6rde",

    # Limits of number fields, built-in results page
    number_between = "Bitte geben Sie eine Zahl von %s bis %s ein.",
    number_min = "Bitte geben Sie eine Zahl ab %s ein.",
    number_max = "Bitte geben Sie eine Zahl bis %s ein.",
    yes = "Ja",
    no = "Nein",
    adaptive_note = "Welche Fragen folgen, h\u00E4ngt von Ihren Antworten ab.",
    processing_response = "Ihre Antwort wird verarbeitet. Bitte warten.",
    response_not_stored = "Ihre Antwort konnte nicht verarbeitet werden. Bitte beantworten Sie diese Frage noch einmal.",
    results_summary = "Zusammenfassung",
    items_completed = "Bearbeitete Fragen:",
    ability_estimate = "Gesch\u00E4tzter Wert:",
    standard_error = "Standardfehler:",
    domain_coverage = "Fragen pro Bereich",
    item_difficulty_trend = "Schwierigkeit der Fragen",
    item_difficulty = "Schwierigkeit",
    ability_progression = "Verlauf der Sch\u00E4tzung",
    item_number_axis = "Nummer der Frage",
    items_axis = "Fragen",
    export_results = "Ergebnisse speichern",
    download_pdf = "Als PDF speichern",
    print_hint = "Im Druckdialog des Browsers k\u00F6nnen Sie die Seite als PDF speichern (Strg+P oder Cmd+P)",
    download_dataset = "Alle Daten herunterladen",
    no_recommendations = "Keine Empfehlungen vorhanden.",
    report_failed = "Die R\u00FCckmeldung konnte nicht erstellt werden.",
    table_item = "Frage",
    table_response = "Antwort",
    table_response_label = "Bedeutung",
    table_correct = "Richtige Antwort",
    table_time = "Zeit (s)"
  ),

  es = list(
    # Basic UI elements
    demo_title = "Informaci\u00F3n Demogr\u00E1fica",
    provide_optional_demographics = "Proporcionar informaci\u00F3n demogr\u00E1fica opcional",
    optional_demographics = "Informaci\u00F3n demogr\u00E1fica opcional",
    answer_questions_experiences = "Responda preguntas sobre sus experiencias, actitudes y comportamientos",
    complete_interactive_questionnaire = "Complete un cuestionario interactivo",
    receive_personalized_feedback = "Reciba comentarios personalizados sobre sus respuestas",
    response_data_questionnaires = "Datos de respuesta de cuestionarios",
    technical_data = "Datos t\u00E9cnicos (duraci\u00F3n de sesi\u00F3n, tiempos de respuesta)",
    no_personal_identifiers = "Sin identificadores personales o informaci\u00F3n de contacto",
    during_study_you_will = "Durante este estudio, usted:",
    we_may_process_data = "Podemos procesar las siguientes categor\u00EDas de datos:",
    study_procedures = "Procedimientos del Estudio",
    categories_of_data = "Categor\u00EDas de Datos",
    article_9_gdpr = "Art\u00EDculo 9(2)(a) GDPR: Consentimiento expl\u00EDcito para categor\u00EDas especiales de datos (si aplica)",
    article_6_gdpr = "Art\u00EDculo 6(1)(a) GDPR: Su consentimiento",
    legitimate_interest = "Inter\u00E9s leg\u00EDtimo: Prop\u00F3sitos de investigaci\u00F3n cient\u00EDfica",
    objection = "Objeci\u00F3n: Objetar al procesamiento basado en intereses leg\u00EDtimos",
    rectification = "Rectificaci\u00F3n: Corregir datos inexactos",
    erasure = "Borrado: Solicitar eliminaci\u00F3n de sus datos",
    portability = "Portabilidad: Recibir sus datos en formato portable",
    restriction = "Restricci\u00F3n: Limitar el procesamiento de sus datos",
    access = "Acceso: Solicitar informaci\u00F3n sobre sus datos",
    complaint = "Queja: Presentar una queja ante autoridades supervisoras",
    welcome_text = "Por favor, proporcione sus detalles demogr\u00E1ficos para comenzar la evaluaci\u00F3n.",
    start_button = "Comenzar Evaluaci\u00F3n",
    submit_button = "Enviar",
    continue_button = "Continuar",
    begin_button = "Comenzar Evaluaci\u00F3n",
    restart_button = "Reiniciar",
    save_button = "Descargar Reporte",
    select_option = "Seleccionar...",

    # Results section
    results_title = "Resultados de la Evaluaci\u00F3n",
    proficiency = "Puntuaci\u00F3n del Rasgo",
    precision = "Precisi\u00F3n de Medici\u00F3n",
    items_administered = "Elementos Completados",
    recommendations = "Recomendaciones",
    assessment_complete = "Evaluaci\u00F3n Completada",

    # Feedback messages
    feedback_correct = "Correcto",
    feedback_incorrect = "Incorrecto",
    timeout_message = "Sesi\u00F3n expirada. Por favor reinicie.",
    auto_close_title = "La sesi\u00F3n se cerrar\u00E1 autom\u00E1ticamente",
    back_button = "Atr\u00E1s",
    complete_button = "Finalizar",
    page_counter = "P\u00E1gina %d de %d",
    data_saved_message = "Sus datos han sido guardados exitosamente.",
    thank_you_title = "Gracias",
    thank_you_message = "Sus respuestas han sido registradas. Gracias por su participaci\u00F3n.",
    no_responses_available = "<p>No hay respuestas disponibles para el an\u00E1lisis.</p>",
    demo_error = "Por favor complete todos los campos requeridos.",
    age_error = "Por favor ingrese una edad v\u00E1lida (1-150).",

    # Consent section
    consent_title = "Consentimiento del Estudio de Investigaci\u00F3n",
    consent_purpose_label = "Prop\u00F3sito:",
    consent_privacy_label = "Privacidad de Datos:",
    consent_privacy_text = "El tratamiento y almacenamiento de los datos se describen en la informaci\u00F3n de protecci\u00F3n de datos del estudio.",
    consent_voluntary_label = "Participaci\u00F3n Voluntaria:",
    consent_voluntary_text = "Puede retirarse en cualquier momento sin penalizaci\u00F3n.",
    consent_checkbox_text = "He le\u00EDdo y entendido la informaci\u00F3n anterior y consiento en participar.",

    # Instructions section
    instructions_title = "Instrucciones",
    instructions_text = "Por favor lea las instrucciones cuidadosamente antes de comenzar la evaluaci\u00F3n.",
    instructions_read_carefully = "Por favor lea las instrucciones cuidadosamente antes de comenzar la evaluaci\u00F3n.",
    instructions_answer_accurately = "Responda cada pregunta tan precisa y r\u00E1pidamente como sea posible.",
    instructions_progress_display = "Su progreso se mostrar\u00E1 en la parte superior de la pantalla.",
    instructions_no_right_wrong = "No hay respuestas correctas o incorrectas; por favor haga lo mejor posible.",
    instructions_click_begin = "Haga clic en 'Comenzar Evaluaci\u00F3n' cuando est\u00E9 listo.",

    # Assessment section
    participant_id = "ID: %s",
    question_progress = "Pregunta %d de %d",
    item_number = "Elemento %d",
    loading_question = "Cargando pregunta...",
    preparing = "Preparando...",
    select_answer = "Seleccione su respuesta:",

    # Demographics
    age_label = "Edad",
    gender_label = "G\u00E9nero",
    education_label = "Educaci\u00F3n",
    demographics_optional_info = "Por favor, proporcione informaci\u00F3n opcional sobre usted mismo. Todos los campos son opcionales y puede omitir cualquier pregunta que prefiera no responder.",
    demographics_provide_info = "Por favor, proporcione informaci\u00F3n sobre %s",
    enter_age = "Ingrese su edad",
    enter_field = "Ingrese %s",
    enter_details = "Ingrese detalles...",
    please_specify = "Por favor, especifique:",
    prefer_not_to_answer = "Prefiero no responder",
    please_select = "Por favor, seleccione...",
    gender_female = "Femenino",
    gender_male = "Masculino",
    gender_other = "Otro",
    gender_prefer_not = "Prefiero no decir",
    education_high_school = "Escuela Secundaria",
    education_bachelor = "Licenciatura",
    education_master = "Maestr\u00EDa",
    education_doctorate = "Doctorado",
    education_other = "Otro",

    
    # Study flow headings
    study_overview = "Resumen del Estudio",
    what_to_expect = "Qu\u00E9 Esperar",
    important_notes = "Notas Importantes",
    research_details = "Detalles de la Investigaci\u00F3n",
    risks_and_benefits = "Riesgos y Beneficios",
    confidentiality = "Confidencialidad",
    contact_information = "Informaci\u00F3n de Contacto",
    consent_to_participate = "Consentimiento para Participar",
    data_use_and_storage = "Uso y Almacenamiento de Datos",
    right_to_withdraw = "Derecho a Retirarse",
    data_controller = "Responsable del Tratamiento",
    legal_basis_for_processing = "Base Legal para el Procesamiento",
    data_retention = "Retenci\u00F3n de Datos",
    your_rights_under_gdpr = "Sus Derechos bajo GDPR",
    data_sharing = "Compartir Datos",
    contact_for_data_protection = "Contacto para Protecci\u00F3n de Datos",
    study_purpose = "Prop\u00F3sito del Estudio",
    research_methodology = "Metodolog\u00EDa de la Investigaci\u00F3n",
    research_implications = "Implicaciones de la Investigaci\u00F3n",
    next_steps = "Pr\u00F3ximos Pasos",
    additional_resources = "Recursos Adicionales",
    support_and_concerns = "Apoyo y Preocupaciones",

    # Study flow labels
    voluntary_participation = "Participaci\u00F3n Voluntaria",
    data_protection = "Protecci\u00F3n de Datos",
    technical_requirements = "Requisitos T\u00E9cnicos",
    principal_investigator = "Investigador Principal",
    institution = "Instituci\u00F3n",
    publication = "Publicaci\u00F3n",
    risks = "Riesgos",
    benefits = "Beneficios",
    address = "Direcci\u00F3n",
    email = "Correo Electr\u00F3nico",
    data_protection_officer = "Delegado de Protecci\u00F3n de Datos",
    supervisory_authority = "Autoridad de Control",

    # Limits of number fields, built-in results page
    number_between = "Por favor, introduzca un n\u00FAmero entre %s y %s.",
    number_min = "Por favor, introduzca un n\u00FAmero a partir de %s.",
    number_max = "Por favor, introduzca un n\u00FAmero de hasta %s.",
    yes = "S\u00ED",
    no = "No",
    adaptive_note = "Las preguntas siguientes dependen de sus respuestas.",
    processing_response = "Procesando su respuesta. Espere, por favor.",
    response_not_stored = "No se pudo procesar su respuesta. Por favor, responda de nuevo a esta pregunta.",
    results_summary = "Resumen",
    items_completed = "Preguntas respondidas:",
    ability_estimate = "Valor estimado:",
    standard_error = "Error est\u00E1ndar:",
    domain_coverage = "Preguntas por \u00E1rea",
    item_difficulty_trend = "Dificultad de las preguntas",
    item_difficulty = "Dificultad",
    ability_progression = "Evoluci\u00F3n de la estimaci\u00F3n",
    item_number_axis = "N\u00FAmero de pregunta",
    items_axis = "Preguntas",
    export_results = "Guardar los resultados",
    download_pdf = "Guardar como PDF",
    print_hint = "En el di\u00E1logo de impresi\u00F3n del navegador puede guardar la p\u00E1gina como PDF (Ctrl+P o Cmd+P)",
    download_dataset = "Descargar todos los datos",
    no_recommendations = "No hay recomendaciones.",
    report_failed = "No se pudo crear el informe.",
    table_item = "Pregunta",
    table_response = "Respuesta",
    table_response_label = "Significado",
    table_correct = "Respuesta correcta",
    table_time = "Tiempo (s)"
  ),

  fr = list(
    # Basic UI elements
    demo_title = "Informations D\u00E9mographiques",
    provide_optional_demographics = "Fournir des informations d\u00E9mographiques optionnelles",
    optional_demographics = "Informations d\u00E9mographiques optionnelles",
    answer_questions_experiences = "R\u00E9pondez \u00E0 des questions sur vos exp\u00E9riences, attitudes et comportements",
    complete_interactive_questionnaire = "Compl\u00E9tez un questionnaire interactif",
    receive_personalized_feedback = "Recevez des commentaires personnalis\u00E9s sur vos r\u00E9ponses",
    response_data_questionnaires = "Donn\u00E9es de r\u00E9ponse des questionnaires",
    technical_data = "Donn\u00E9es techniques (dur\u00E9e de session, temps de r\u00E9ponse)",
    no_personal_identifiers = "Aucun identifiant personnel ou information de contact",
    during_study_you_will = "Pendant cette \u00E9tude, vous :",
    we_may_process_data = "Nous pouvons traiter les cat\u00E9gories de donn\u00E9es suivantes :",
    study_procedures = "Proc\u00E9dures de l'\u00C9tude",
    categories_of_data = "Cat\u00E9gories de Donn\u00E9es",
    article_9_gdpr = "Article 9(2)(a) RGPD : Consentement explicite pour les cat\u00E9gories sp\u00E9ciales de donn\u00E9es (si applicable)",
    article_6_gdpr = "Article 6(1)(a) RGPD : Votre consentement",
    legitimate_interest = "Int\u00E9r\u00EAt l\u00E9gitime : Fins de recherche scientifique",
    objection = "Opposition : S'opposer au traitement bas\u00E9 sur des int\u00E9r\u00EAts l\u00E9gitimes",
    rectification = "Rectification : Corriger des donn\u00E9es inexactes",
    erasure = "Effacement : Demander la suppression de vos donn\u00E9es",
    portability = "Portabilit\u00E9 : Recevoir vos donn\u00E9es dans un format portable",
    restriction = "Restriction : Limiter le traitement de vos donn\u00E9es",
    access = "Acc\u00E8s : Demander des informations sur vos donn\u00E9es",
    complaint = "Plainte : D\u00E9poser une plainte aupr\u00E8s des autorit\u00E9s de surveillance",
    welcome_text = "Veuillez fournir vos informations d\u00E9mographiques pour commencer l'\u00E9valuation.",
    start_button = "Commencer l'\u00C9valuation",
    submit_button = "Soumettre",
    continue_button = "Continuer",
    begin_button = "Commencer l'\u00C9valuation",
    restart_button = "Red\u00E9marrer",
    save_button = "T\u00E9l\u00E9charger le Rapport",
    select_option = "S\u00E9lectionner...",

    # Results section
    results_title = "R\u00E9sultats de l'\u00C9valuation",
    proficiency = "Score du Trait",
    precision = "Pr\u00E9cision de Mesure",
    items_administered = "\u00C9l\u00E9ments Termin\u00E9s",
    recommendations = "Recommandations",
    assessment_complete = "\u00C9valuation Termin\u00E9e",

    # Feedback messages
    feedback_correct = "Correct",
    feedback_incorrect = "Incorrect",
    timeout_message = "Session expir\u00E9e. Veuillez red\u00E9marrer.",
    auto_close_title = "La session se fermera automatiquement",
    back_button = "Retour",
    complete_button = "Terminer",
    page_counter = "Page %d sur %d",
    data_saved_message = "Vos donn\u00E9es ont \u00E9t\u00E9 enregistr\u00E9es avec succ\u00E8s.",
    thank_you_title = "Merci",
    thank_you_message = "Vos r\u00E9ponses ont \u00E9t\u00E9 enregistr\u00E9es. Merci de votre participation.",
    no_responses_available = "<p>Aucune r\u00E9ponse disponible pour l'analyse.</p>",
    demo_error = "Veuillez remplir tous les champs requis.",
    age_error = "Veuillez entrer un \u00E2ge valide (1-150).",

    # Consent section
    consent_title = "Consentement \u00E0 l'\u00C9tude de Recherche",
    consent_purpose_label = "But :",
    consent_privacy_label = "Confidentialit\u00E9 des Donn\u00E9es :",
    consent_privacy_text = "Toutes les donn\u00E9es sont stock\u00E9es en toute s\u00E9curit\u00E9 et trait\u00E9es conform\u00E9ment aux directives institutionnelles et RGPD.",
    consent_voluntary_label = "Participation Volontaire :",
    consent_voluntary_text = "Vous pouvez vous retirer \u00E0 tout moment sans p\u00E9nalit\u00E9.",
    consent_checkbox_text = "J'ai lu et compris les informations ci-dessus et consens \u00E0 participer.",

    # Instructions section
    instructions_title = "Instructions",
    instructions_text = "Veuillez lire attentivement les instructions avant de commencer l'\u00E9valuation.",
    instructions_read_carefully = "Veuillez lire attentivement les instructions avant de commencer l'\u00E9valuation.",
    instructions_answer_accurately = "R\u00E9pondez \u00E0 chaque question aussi pr\u00E9cis\u00E9ment et rapidement que possible.",
    instructions_progress_display = "Votre progression sera affich\u00E9e en haut de l'\u00E9cran.",
    instructions_no_right_wrong = "Il n'y a pas de bonnes ou mauvaises r\u00E9ponses ; faites de votre mieux.",
    instructions_click_begin = "Cliquez sur 'Commencer l'\u00C9valuation' quand vous \u00EAtes pr\u00EAt.",

    # Assessment section
    participant_id = "ID : %s",
    question_progress = "Question %d sur %d",
    item_number = "\u00C9l\u00E9ment %d",
    loading_question = "Chargement de la question...",
    preparing = "Pr\u00E9paration...",
    select_answer = "S\u00E9lectionnez votre r\u00E9ponse :",

    # Demographics
    age_label = "\u00C2ge",
    gender_label = "Genre",
    education_label = "\u00C9ducation",
    demographics_optional_info = "Veuillez fournir quelques informations optionnelles sur vous-m\u00EAme. Tous les champs sont optionnels et vous pouvez ignorer toute question que vous pr\u00E9f\u00E9rez ne pas r\u00E9pondre.",
    demographics_provide_info = "Veuillez fournir des informations sur %s",
    enter_age = "Entrez votre \u00E2ge",
    enter_field = "Entrez %s",
    enter_details = "Entrez les d\u00E9tails...",
    please_specify = "Veuillez pr\u00E9ciser :",
    prefer_not_to_answer = "Pr\u00E9f\u00E8re ne pas r\u00E9pondre",
    please_select = "Veuillez s\u00E9lectionner...",
    gender_female = "Femme",
    gender_male = "Homme",
    gender_other = "Autre",
    gender_prefer_not = "Pr\u00E9f\u00E8re ne pas dire",
    education_high_school = "Lyc\u00E9e",
    education_bachelor = "Licence",
    education_master = "Master",
    education_doctorate = "Doctorat",
    education_other = "Autre",

    
    # Study flow headings
    study_overview = "Aper\u00E7u de l'\u00C9tude",
    what_to_expect = "\u00C0 Quoi S'attendre",
    important_notes = "Notes Importantes",
    research_details = "D\u00E9tails de la Recherche",
    risks_and_benefits = "Risques et Avantages",
    confidentiality = "Confidentialit\u00E9",
    contact_information = "Informations de Contact",
    consent_to_participate = "Consentement \u00E0 Participer",
    data_use_and_storage = "Utilisation et Stockage des Donn\u00E9es",
    right_to_withdraw = "Droit de Se Retirer",
    data_controller = "Responsable du Traitement",
    legal_basis_for_processing = "Base L\u00E9gale du Traitement",
    data_retention = "Conservation des Donn\u00E9es",
    your_rights_under_gdpr = "Vos Droits selon le RGPD",
    data_sharing = "Partage de Donn\u00E9es",
    contact_for_data_protection = "Contact pour la Protection des Donn\u00E9es",
    study_purpose = "But de l'\u00C9tude",
    research_methodology = "M\u00E9thodologie de Recherche",
    research_implications = "Implications de la Recherche",
    next_steps = "Prochaines \u00C9tapes",
    additional_resources = "Ressources Suppl\u00E9mentaires",
    support_and_concerns = "Soutien et Pr\u00E9occupations",

    # Study flow labels
    voluntary_participation = "Participation Volontaire",
    data_protection = "Protection des Donn\u00E9es",
    technical_requirements = "Exigences Techniques",
    principal_investigator = "Chercheur Principal",
    institution = "Institution",
    publication = "Publication",
    risks = "Risques",
    benefits = "Avantages",
    address = "Adresse",
    email = "E-mail",
    data_protection_officer = "D\u00E9l\u00E9gu\u00E9 \u00E0 la Protection des Donn\u00E9es",
    supervisory_authority = "Autorit\u00E9 de Surveillance",

    # Limits of number fields, built-in results page
    number_between = "Veuillez entrer un nombre entre %s et %s.",
    number_min = "Veuillez entrer un nombre \u00E0 partir de %s.",
    number_max = "Veuillez entrer un nombre inf\u00E9rieur ou \u00E9gal \u00E0 %s.",
    yes = "Oui",
    no = "Non",
    adaptive_note = "Les questions suivantes d\u00E9pendent de vos r\u00E9ponses.",
    processing_response = "Traitement de votre r\u00E9ponse. Veuillez patienter.",
    response_not_stored = "Votre r\u00E9ponse n'a pas pu \u00EAtre trait\u00E9e. Veuillez r\u00E9pondre \u00E0 nouveau \u00E0 cette question.",
    results_summary = "R\u00E9sum\u00E9",
    items_completed = "Questions trait\u00E9es :",
    ability_estimate = "Valeur estim\u00E9e :",
    standard_error = "Erreur standard :",
    domain_coverage = "Questions par domaine",
    item_difficulty_trend = "Difficult\u00E9 des questions",
    item_difficulty = "Difficult\u00E9",
    ability_progression = "\u00C9volution de l'estimation",
    item_number_axis = "Num\u00E9ro de la question",
    items_axis = "Questions",
    export_results = "Enregistrer les r\u00E9sultats",
    download_pdf = "Enregistrer en PDF",
    print_hint = "La bo\u00EEte de dialogue d'impression du navigateur permet d'enregistrer la page en PDF (Ctrl+P ou Cmd+P)",
    download_dataset = "T\u00E9l\u00E9charger toutes les donn\u00E9es",
    no_recommendations = "Aucune recommandation.",
    report_failed = "Le rapport n'a pas pu \u00EAtre cr\u00E9\u00E9.",
    table_item = "Question",
    table_response = "R\u00E9ponse",
    table_response_label = "Signification",
    table_correct = "Bonne r\u00E9ponse",
    table_time = "Temps (s)"
  ),

  fa = list(
    # Basic UI elements
    demo_title = "\u0627\u0637\u0644\u0627\u0639\u0627\u062a \u062c\u0645\u0639\u06cc\u062a\u200c\u0634\u0646\u0627\u062e\u062a\u06cc",
    provide_optional_demographics = "\u0627\u0631\u0627\u0626\u0647 \u0627\u0637\u0644\u0627\u0639\u0627\u062a \u0627\u062e\u062a\u06cc\u0627\u0631\u06cc \u062c\u0645\u0639\u06cc\u062a\u200c\u0634\u0646\u0627\u062e\u062a\u06cc",
    optional_demographics = "\u0627\u0637\u0644\u0627\u0639\u0627\u062a \u0627\u062e\u062a\u06cc\u0627\u0631\u06cc \u062c\u0645\u0639\u06cc\u062a\u200c\u0634\u0646\u0627\u062e\u062a\u06cc",
    answer_questions_experiences = "\u067e\u0627\u0633\u062e \u0628\u0647 \u0633\u0648\u0627\u0644\u0627\u062a \u062f\u0631\u0628\u0627\u0631\u0647 \u062a\u062c\u0631\u0628\u06cc\u0627\u062a\u060c \u0646\u06af\u0631\u0634\u200c\u0647\u0627 \u0648 \u0631\u0641\u062a\u0627\u0631\u0647\u0627\u06cc \u0634\u0645\u0627",
    complete_interactive_questionnaire = "\u062a\u06a9\u0645\u06cc\u0644 \u067e\u0631\u0633\u0634\u0646\u0627\u0645\u0647 \u062a\u0639\u0627\u0645\u0644\u06cc",
    receive_personalized_feedback = "\u062f\u0631\u06cc\u0627\u0641\u062a \u0628\u0627\u0632\u062e\u0648\u0631\u062f \u0634\u062e\u0635\u06cc\u200c\u0633\u0627\u0632\u06cc \u0634\u062f\u0647",
    response_data_questionnaires = "\u062f\u0627\u062f\u0647\u200c\u0647\u0627\u06cc \u067e\u0627\u0633\u062e \u0627\u0632 \u067e\u0631\u0633\u0634\u0646\u0627\u0645\u0647\u200c\u0647\u0627",
    technical_data = "\u062f\u0627\u062f\u0647\u200c\u0647\u0627\u06cc \u0641\u0646\u06cc (\u0645\u062f\u062a \u062c\u0644\u0633\u0647\u060c \u0632\u0645\u0627\u0646 \u067e\u0627\u0633\u062e)",
    no_personal_identifiers = "\u0628\u062f\u0648\u0646 \u0634\u0646\u0627\u0633\u0647\u200c\u0647\u0627\u06cc \u0634\u062e\u0635\u06cc \u06cc\u0627 \u0627\u0637\u0644\u0627\u0639\u0627\u062a \u062a\u0645\u0627\u0633",
    during_study_you_will = "\u062f\u0631 \u0637\u0648\u0644 \u0627\u06cc\u0646 \u0645\u0637\u0627\u0644\u0639\u0647\u060c \u0634\u0645\u0627:",
    we_may_process_data = "\u0645\u0645\u06a9\u0646 \u0627\u0633\u062a \u062f\u0627\u062f\u0647\u200c\u0647\u0627\u06cc \u0632\u06cc\u0631 \u0631\u0627 \u067e\u0631\u062f\u0627\u0632\u0634 \u06a9\u0646\u06cc\u0645:",
    study_procedures = "\u0631\u0648\u0634\u200c\u0647\u0627\u06cc \u0645\u0637\u0627\u0644\u0639\u0647",
    categories_of_data = "\u062f\u0633\u062a\u0647\u200c\u0628\u0646\u062f\u06cc \u062f\u0627\u062f\u0647\u200c\u0647\u0627",
    article_9_gdpr = "\u0645\u0627\u062f\u0647 \u06f9(\u06f2)(\u0627\u0644\u0641) GDPR: \u0631\u0636\u0627\u06cc\u062a \u0635\u0631\u06cc\u062d",
    article_6_gdpr = "\u0645\u0627\u062f\u0647 \u06f6(\u06f1)(\u0627\u0644\u0641) GDPR: \u0631\u0636\u0627\u06cc\u062a \u0634\u0645\u0627",
    legitimate_interest = "\u0645\u0646\u0627\u0641\u0639 \u0645\u0634\u0631\u0648\u0639: \u0627\u0647\u062f\u0627\u0641 \u062a\u062d\u0642\u06cc\u0642\u0627\u062a \u0639\u0644\u0645\u06cc",
    objection = "\u0627\u0639\u062a\u0631\u0627\u0636: \u0645\u062e\u0627\u0644\u0641\u062a \u0628\u0627 \u067e\u0631\u062f\u0627\u0632\u0634",
    rectification = "\u0627\u0635\u0644\u0627\u062d: \u062a\u0635\u062d\u06cc\u062d \u062f\u0627\u062f\u0647\u200c\u0647\u0627\u06cc \u0646\u0627\u062f\u0631\u0633\u062a",
    erasure = "\u062d\u0630\u0641: \u062f\u0631\u062e\u0648\u0627\u0633\u062a \u062d\u0630\u0641 \u062f\u0627\u062f\u0647\u200c\u0647\u0627",
    portability = "\u0642\u0627\u0628\u0644\u06cc\u062a \u0627\u0646\u062a\u0642\u0627\u0644: \u062f\u0631\u06cc\u0627\u0641\u062a \u062f\u0627\u062f\u0647\u200c\u0647\u0627",
    restriction = "\u0645\u062d\u062f\u0648\u062f\u06cc\u062a: \u0645\u062d\u062f\u0648\u062f \u06a9\u0631\u062f\u0646 \u067e\u0631\u062f\u0627\u0632\u0634",
    access = "\u062f\u0633\u062a\u0631\u0633\u06cc: \u062f\u0631\u062e\u0648\u0627\u0633\u062a \u0627\u0637\u0644\u0627\u0639\u0627\u062a",
    complaint = "\u0634\u06a9\u0627\u06cc\u062a: \u0634\u06a9\u0627\u06cc\u062a \u0628\u0647 \u0645\u0631\u0627\u062c\u0639 \u0646\u0638\u0627\u0631\u062a\u06cc",
    welcome_text = "\u0644\u0637\u0641\u0627\u064b \u0627\u0637\u0644\u0627\u0639\u0627\u062a \u062c\u0645\u0639\u06cc\u062a\u200c\u0634\u0646\u0627\u062e\u062a\u06cc \u062e\u0648\u062f \u0631\u0627 \u0648\u0627\u0631\u062f \u06a9\u0646\u06cc\u062f.",
    start_button = "\u0634\u0631\u0648\u0639 \u0627\u0631\u0632\u06cc\u0627\u0628\u06cc",
    submit_button = "\u0627\u0631\u0633\u0627\u0644",
    continue_button = "\u0627\u062f\u0627\u0645\u0647",
    begin_button = "\u0634\u0631\u0648\u0639 \u0627\u0631\u0632\u06cc\u0627\u0628\u06cc",
    restart_button = "\u0634\u0631\u0648\u0639 \u0645\u062c\u062f\u062f",
    save_button = "\u062f\u0627\u0646\u0644\u0648\u062f \u06af\u0632\u0627\u0631\u0634",
    select_option = "\u0627\u0646\u062a\u062e\u0627\u0628...",

    # Results section
    results_title = "\u0646\u062a\u0627\u06cc\u062c \u0627\u0631\u0632\u06cc\u0627\u0628\u06cc",
    proficiency = "\u0627\u0645\u062a\u06cc\u0627\u0632 \u0648\u06cc\u0698\u06af\u06cc",
    precision = "\u062f\u0642\u062a \u0627\u0646\u062f\u0627\u0632\u0647\u200c\u06af\u06cc\u0631\u06cc",
    items_administered = "\u0633\u0648\u0627\u0644\u0627\u062a \u062a\u06a9\u0645\u06cc\u0644\u200c\u0634\u062f\u0647",
    recommendations = "\u062a\u0648\u0635\u06cc\u0647\u200c\u0647\u0627",
    assessment_complete = "\u0627\u0631\u0632\u06cc\u0627\u0628\u06cc \u062a\u06a9\u0645\u06cc\u0644 \u0634\u062f",

    # Feedback messages
    feedback_correct = "\u0635\u062d\u06cc\u062d",
    feedback_incorrect = "\u0646\u0627\u062f\u0631\u0633\u062a",
    timeout_message = "\u062c\u0644\u0633\u0647 \u0645\u0646\u0642\u0636\u06cc \u0634\u062f. \u0644\u0637\u0641\u0627\u064b \u062f\u0648\u0628\u0627\u0631\u0647 \u0634\u0631\u0648\u0639 \u06a9\u0646\u06cc\u062f.",
    auto_close_title = "\u062c\u0644\u0633\u0647 \u0628\u0647 \u0637\u0648\u0631 \u062e\u0648\u062f\u06a9\u0627\u0631 \u0628\u0633\u062a\u0647 \u0645\u06cc\u200c\u0634\u0648\u062f",
    back_button = "\u0628\u0627\u0632\u06af\u0634\u062a",
    complete_button = "\u067e\u0627\u06cc\u0627\u0646",
    page_counter = "\u0635\u0641\u062d\u0647 %d \u0627\u0632 %d",
    data_saved_message = "\u062f\u0627\u062f\u0647\u200c\u0647\u0627\u06cc \u0634\u0645\u0627 \u0628\u0627 \u0645\u0648\u0641\u0642\u06cc\u062a \u0630\u062e\u06cc\u0631\u0647 \u0634\u062f.",
    thank_you_title = "\u0645\u062a\u0634\u06a9\u0631\u06cc\u0645",
    thank_you_message = "\u067e\u0627\u0633\u062e\u200c\u0647\u0627\u06cc \u0634\u0645\u0627 \u0630\u062e\u06cc\u0631\u0647 \u0634\u062f. \u0627\u0632 \u0645\u0634\u0627\u0631\u06a9\u062a \u0634\u0645\u0627 \u0645\u062a\u0634\u06a9\u0631\u06cc\u0645.",
    no_responses_available = "<p>\u0647\u06cc\u0686 \u067e\u0627\u0633\u062e\u06cc \u0628\u0631\u0627\u06cc \u062a\u062d\u0644\u06cc\u0644 \u0645\u0648\u062c\u0648\u062f \u0646\u06cc\u0633\u062a.</p>",
    demo_error = "\u0644\u0637\u0641\u0627\u064b \u062a\u0645\u0627\u0645 \u0641\u06cc\u0644\u062f\u0647\u0627\u06cc \u0644\u0627\u0632\u0645 \u0631\u0627 \u067e\u0631 \u06a9\u0646\u06cc\u062f.",
    age_error = "\u0644\u0637\u0641\u0627\u064b \u06cc\u06a9 \u0633\u0646 \u0645\u0639\u062a\u0628\u0631 \u0648\u0627\u0631\u062f \u06a9\u0646\u06cc\u062f (1-150).",

    # Consent section
    consent_title = "\u0631\u0636\u0627\u06cc\u062a\u200c\u0646\u0627\u0645\u0647 \u0645\u0637\u0627\u0644\u0639\u0647",
    consent_purpose_label = "\u0647\u062f\u0641:",
    consent_privacy_label = "\u062d\u0631\u06cc\u0645 \u062e\u0635\u0648\u0635\u06cc \u062f\u0627\u062f\u0647\u200c\u0647\u0627:",
    consent_privacy_text = "\u062a\u0645\u0627\u0645 \u062f\u0627\u062f\u0647\u200c\u0647\u0627 \u0628\u0647 \u0635\u0648\u0631\u062a \u0627\u0645\u0646 \u0630\u062e\u06cc\u0631\u0647 \u0648 \u0637\u0628\u0642 \u0645\u0642\u0631\u0631\u0627\u062a \u067e\u0631\u062f\u0627\u0632\u0634 \u0645\u06cc\u200c\u0634\u0648\u0646\u062f.",
    consent_voluntary_label = "\u0645\u0634\u0627\u0631\u06a9\u062a \u062f\u0627\u0648\u0637\u0644\u0628\u0627\u0646\u0647:",
    consent_voluntary_text = "\u0645\u06cc\u200c\u062a\u0648\u0627\u0646\u06cc\u062f \u062f\u0631 \u0647\u0631 \u0632\u0645\u0627\u0646 \u0628\u062f\u0648\u0646 \u067e\u06cc\u0627\u0645\u062f \u062e\u0627\u0631\u062c \u0634\u0648\u06cc\u062f.",
    consent_checkbox_text = "\u0627\u0637\u0644\u0627\u0639\u0627\u062a \u0641\u0648\u0642 \u0631\u0627 \u062e\u0648\u0627\u0646\u062f\u0647 \u0648 \u062f\u0631\u06a9 \u06a9\u0631\u062f\u0647\u200c\u0627\u0645 \u0648 \u0631\u0636\u0627\u06cc\u062a \u062e\u0648\u062f \u0631\u0627 \u0628\u0631\u0627\u06cc \u0645\u0634\u0627\u0631\u06a9\u062a \u0627\u0639\u0644\u0627\u0645 \u0645\u06cc\u200c\u06a9\u0646\u0645.",

    # Instructions section
    instructions_title = "\u062f\u0633\u062a\u0648\u0631\u0627\u0644\u0639\u0645\u0644\u200c\u0647\u0627",
    instructions_text = "\u0644\u0637\u0641\u0627\u064b \u0642\u0628\u0644 \u0627\u0632 \u0634\u0631\u0648\u0639 \u062f\u0633\u062a\u0648\u0631\u0627\u0644\u0639\u0645\u0644\u200c\u0647\u0627 \u0631\u0627 \u0628\u062e\u0648\u0627\u0646\u06cc\u062f.",
    instructions_read_carefully = "\u0644\u0637\u0641\u0627\u064b \u0642\u0628\u0644 \u0627\u0632 \u0634\u0631\u0648\u0639 \u062f\u0633\u062a\u0648\u0631\u0627\u0644\u0639\u0645\u0644\u200c\u0647\u0627 \u0631\u0627 \u0628\u0647 \u062f\u0642\u062a \u0645\u0637\u0627\u0644\u0639\u0647 \u06a9\u0646\u06cc\u062f.",
    instructions_answer_accurately = "\u0647\u0631 \u0633\u0648\u0627\u0644 \u0631\u0627 \u062a\u0627 \u062d\u062f \u0645\u0645\u06a9\u0646 \u062f\u0642\u06cc\u0642 \u067e\u0627\u0633\u062e \u062f\u0647\u06cc\u062f.",
    instructions_progress_display = "\u067e\u06cc\u0634\u0631\u0641\u062a \u0634\u0645\u0627 \u062f\u0631 \u0628\u0627\u0644\u0627\u06cc \u0635\u0641\u062d\u0647 \u0646\u0645\u0627\u06cc\u0634 \u062f\u0627\u062f\u0647 \u0645\u06cc\u200c\u0634\u0648\u062f.",
    instructions_no_right_wrong = "\u0647\u06cc\u0686 \u067e\u0627\u0633\u062e \u062f\u0631\u0633\u062a \u06cc\u0627 \u063a\u0644\u0637\u06cc \u0648\u062c\u0648\u062f \u0646\u062f\u0627\u0631\u062f.",
    instructions_click_begin = "\u0648\u0642\u062a\u06cc \u0622\u0645\u0627\u062f\u0647 \u0634\u062f\u06cc\u062f \u0631\u0648\u06cc '\u0634\u0631\u0648\u0639 \u0627\u0631\u0632\u06cc\u0627\u0628\u06cc' \u06a9\u0644\u06cc\u06a9 \u06a9\u0646\u06cc\u062f.",

    # Assessment section
    participant_id = "\u0634\u0646\u0627\u0633\u0647: %s",
    question_progress = "\u0633\u0648\u0627\u0644 %d \u0627\u0632 %d",
    item_number = "\u0633\u0648\u0627\u0644 %d",
    loading_question = "\u062f\u0631 \u062d\u0627\u0644 \u0628\u0627\u0631\u06af\u0630\u0627\u0631\u06cc...",
    preparing = "\u062f\u0631 \u062d\u0627\u0644 \u0622\u0645\u0627\u062f\u0647\u200c\u0633\u0627\u0632\u06cc...",
    select_answer = "\u067e\u0627\u0633\u062e \u062e\u0648\u062f \u0631\u0627 \u0627\u0646\u062a\u062e\u0627\u0628 \u06a9\u0646\u06cc\u062f:",

    # Demographics
    age_label = "\u0633\u0646",
    gender_label = "\u062c\u0646\u0633\u06cc\u062a",
    education_label = "\u062a\u062d\u0635\u06cc\u0644\u0627\u062a",
    demographics_optional_info = "\u0644\u0637\u0641\u0627\u064b \u0628\u0631\u062e\u06cc \u0627\u0637\u0644\u0627\u0639\u0627\u062a \u0627\u062e\u062a\u06cc\u0627\u0631\u06cc \u062f\u0631\u0628\u0627\u0631\u0647 \u062e\u0648\u062f \u0627\u0631\u0627\u0626\u0647 \u062f\u0647\u06cc\u062f.",
    demographics_provide_info = "\u0644\u0637\u0641\u0627\u064b \u0627\u0637\u0644\u0627\u0639\u0627\u062a \u062f\u0631\u0628\u0627\u0631\u0647 %s \u0627\u0631\u0627\u0626\u0647 \u062f\u0647\u06cc\u062f",
    enter_age = "\u0633\u0646 \u062e\u0648\u062f \u0631\u0627 \u0648\u0627\u0631\u062f \u06a9\u0646\u06cc\u062f",
    enter_field = "%s \u0631\u0627 \u0648\u0627\u0631\u062f \u06a9\u0646\u06cc\u062f",
    enter_details = "\u062c\u0632\u0626\u06cc\u0627\u062a \u0631\u0627 \u0648\u0627\u0631\u062f \u06a9\u0646\u06cc\u062f...",
    please_specify = "\u0644\u0637\u0641\u0627\u064b \u0645\u0634\u062e\u0635 \u06a9\u0646\u06cc\u062f:",
    prefer_not_to_answer = "\u062a\u0631\u062c\u06cc\u062d \u0645\u06cc\u200c\u062f\u0647\u0645 \u067e\u0627\u0633\u062e \u0646\u062f\u0647\u0645",
    please_select = "\u0644\u0637\u0641\u0627\u064b \u0627\u0646\u062a\u062e\u0627\u0628 \u06a9\u0646\u06cc\u062f...",
    gender_female = "\u0632\u0646",
    gender_male = "\u0645\u0631\u062f",
    gender_other = "\u0633\u0627\u06cc\u0631",
    gender_prefer_not = "\u062a\u0631\u062c\u06cc\u062d \u0645\u06cc\u200c\u062f\u0647\u0645 \u0646\u06af\u0648\u06cc\u0645",
    education_high_school = "\u062f\u06cc\u067e\u0644\u0645",
    education_bachelor = "\u06a9\u0627\u0631\u0634\u0646\u0627\u0633\u06cc",
    education_master = "\u06a9\u0627\u0631\u0634\u0646\u0627\u0633\u06cc \u0627\u0631\u0634\u062f",
    education_doctorate = "\u062f\u06a9\u062a\u0631\u0627",
    education_other = "\u0633\u0627\u06cc\u0631",

    # Study flow headings
    study_overview = "\u0645\u0631\u0648\u0631 \u0645\u0637\u0627\u0644\u0639\u0647",
    what_to_expect = "\u0686\u0647 \u0627\u0646\u062a\u0638\u0627\u0631\u06cc \u062f\u0627\u0634\u062a\u0647 \u0628\u0627\u0634\u06cc\u062f",
    important_notes = "\u0646\u06a9\u0627\u062a \u0645\u0647\u0645",
    research_details = "\u062c\u0632\u0626\u06cc\u0627\u062a \u062a\u062d\u0642\u06cc\u0642",
    risks_and_benefits = "\u062e\u0637\u0631\u0627\u062a \u0648 \u0645\u0632\u0627\u06cc\u0627",
    confidentiality = "\u0645\u062d\u0631\u0645\u0627\u0646\u06af\u06cc",
    contact_information = "\u0627\u0637\u0644\u0627\u0639\u0627\u062a \u062a\u0645\u0627\u0633",
    consent_to_participate = "\u0631\u0636\u0627\u06cc\u062a \u0628\u0631\u0627\u06cc \u0645\u0634\u0627\u0631\u06a9\u062a",
    data_use_and_storage = "\u0627\u0633\u062a\u0641\u0627\u062f\u0647 \u0648 \u0630\u062e\u06cc\u0631\u0647\u200c\u0633\u0627\u0632\u06cc \u062f\u0627\u062f\u0647",
    right_to_withdraw = "\u062d\u0642 \u0627\u0646\u0635\u0631\u0627\u0641",
    data_controller = "\u0645\u0633\u0626\u0648\u0644 \u062f\u0627\u062f\u0647",
    legal_basis_for_processing = "\u0645\u0628\u0646\u0627\u06cc \u0642\u0627\u0646\u0648\u0646\u06cc \u067e\u0631\u062f\u0627\u0632\u0634",
    data_retention = "\u0646\u06af\u0647\u062f\u0627\u0631\u06cc \u062f\u0627\u062f\u0647",
    your_rights_under_gdpr = "\u062d\u0642\u0648\u0642 \u0634\u0645\u0627",
    data_sharing = "\u0627\u0634\u062a\u0631\u0627\u06a9\u200c\u06af\u0630\u0627\u0631\u06cc \u062f\u0627\u062f\u0647",
    contact_for_data_protection = "\u062a\u0645\u0627\u0633 \u0628\u0631\u0627\u06cc \u062d\u0641\u0627\u0638\u062a \u0627\u0632 \u062f\u0627\u062f\u0647",
    study_purpose = "\u0647\u062f\u0641 \u0645\u0637\u0627\u0644\u0639\u0647",
    research_methodology = "\u0631\u0648\u0634\u200c\u0634\u0646\u0627\u0633\u06cc \u062a\u062d\u0642\u06cc\u0642",
    research_implications = "\u067e\u06cc\u0627\u0645\u062f\u0647\u0627\u06cc \u062a\u062d\u0642\u06cc\u0642",
    next_steps = "\u0645\u0631\u0627\u062d\u0644 \u0628\u0639\u062f\u06cc",
    additional_resources = "\u0645\u0646\u0627\u0628\u0639 \u0628\u06cc\u0634\u062a\u0631",
    support_and_concerns = "\u067e\u0634\u062a\u06cc\u0628\u0627\u0646\u06cc \u0648 \u0646\u06af\u0631\u0627\u0646\u06cc\u200c\u0647\u0627",

    # Study flow labels
    voluntary_participation = "\u0645\u0634\u0627\u0631\u06a9\u062a \u062f\u0627\u0648\u0637\u0644\u0628\u0627\u0646\u0647",
    data_protection = "\u062d\u0641\u0627\u0638\u062a \u0627\u0632 \u062f\u0627\u062f\u0647",
    technical_requirements = "\u0627\u0644\u0632\u0627\u0645\u0627\u062a \u0641\u0646\u06cc",
    principal_investigator = "\u0645\u062d\u0642\u0642 \u0627\u0635\u0644\u06cc",
    institution = "\u0645\u0648\u0633\u0633\u0647",
    publication = "\u0627\u0646\u062a\u0634\u0627\u0631",
    risks = "\u062e\u0637\u0631\u0627\u062a",
    benefits = "\u0645\u0632\u0627\u06cc\u0627",
    address = "\u0622\u062f\u0631\u0633",
    email = "\u0627\u06cc\u0645\u06cc\u0644",
    data_protection_officer = "\u0645\u0633\u0626\u0648\u0644 \u062d\u0641\u0627\u0638\u062a \u0627\u0632 \u062f\u0627\u062f\u0647",
    supervisory_authority = "\u0645\u0642\u0627\u0645 \u0646\u0638\u0627\u0631\u062a\u06cc",

    # Limits of number fields, built-in results page
    number_between = "\u0644\u0637\u0641\u0627\u064B \u0639\u062F\u062F\u06CC \u0627\u0632 %s \u062A\u0627 %s \u0648\u0627\u0631\u062F \u06A9\u0646\u06CC\u062F.",
    number_min = "\u0644\u0637\u0641\u0627\u064B \u0639\u062F\u062F\u06CC \u062D\u062F\u0627\u0642\u0644 \u0628\u0631\u0627\u0628\u0631 \u0628\u0627 %s \u0648\u0627\u0631\u062F \u06A9\u0646\u06CC\u062F.",
    number_max = "\u0644\u0637\u0641\u0627\u064B \u0639\u062F\u062F\u06CC \u062D\u062F\u0627\u06A9\u062B\u0631 \u0628\u0631\u0627\u0628\u0631 \u0628\u0627 %s \u0648\u0627\u0631\u062F \u06A9\u0646\u06CC\u062F.",
    yes = "\u0628\u0644\u0647",
    no = "\u062E\u06CC\u0631",
    adaptive_note = "\u067E\u0631\u0633\u0634\u200C\u0647\u0627\u06CC \u0628\u0639\u062F\u06CC \u0628\u0647 \u067E\u0627\u0633\u062E\u200C\u0647\u0627\u06CC \u0634\u0645\u0627 \u0628\u0633\u062A\u06AF\u06CC \u062F\u0627\u0631\u062F.",
    processing_response = "\u067E\u0627\u0633\u062E \u0634\u0645\u0627 \u062F\u0631 \u062D\u0627\u0644 \u067E\u0631\u062F\u0627\u0632\u0634 \u0627\u0633\u062A. \u0644\u0637\u0641\u0627\u064B \u0635\u0628\u0631 \u06A9\u0646\u06CC\u062F.",
    response_not_stored = "\u067E\u0627\u0633\u062E \u0634\u0645\u0627 \u067E\u0631\u062F\u0627\u0632\u0634 \u0646\u0634\u062F. \u0644\u0637\u0641\u0627\u064B \u062F\u0648\u0628\u0627\u0631\u0647 \u0628\u0647 \u0627\u06CC\u0646 \u067E\u0631\u0633\u0634 \u067E\u0627\u0633\u062E \u062F\u0647\u06CC\u062F.",
    results_summary = "\u062E\u0644\u0627\u0635\u0647",
    items_completed = "\u067E\u0631\u0633\u0634\u200C\u0647\u0627\u06CC \u067E\u0627\u0633\u062E\u200C\u062F\u0627\u062F\u0647\u200C\u0634\u062F\u0647:",
    ability_estimate = "\u0645\u0642\u062F\u0627\u0631 \u0628\u0631\u0622\u0648\u0631\u062F\u0634\u062F\u0647:",
    standard_error = "\u062E\u0637\u0627\u06CC \u0645\u0639\u06CC\u0627\u0631:",
    domain_coverage = "\u067E\u0631\u0633\u0634\u200C\u0647\u0627 \u062F\u0631 \u0647\u0631 \u062D\u0648\u0632\u0647",
    item_difficulty_trend = "\u062F\u0634\u0648\u0627\u0631\u06CC \u067E\u0631\u0633\u0634\u200C\u0647\u0627",
    item_difficulty = "\u062F\u0634\u0648\u0627\u0631\u06CC",
    ability_progression = "\u0631\u0648\u0646\u062F \u0628\u0631\u0622\u0648\u0631\u062F",
    item_number_axis = "\u0634\u0645\u0627\u0631\u0647\u0654 \u067E\u0631\u0633\u0634",
    items_axis = "\u067E\u0631\u0633\u0634\u200C\u0647\u0627",
    export_results = "\u0630\u062E\u06CC\u0631\u0647\u0654 \u0646\u062A\u0627\u06CC\u062C",
    download_pdf = "\u0630\u062E\u06CC\u0631\u0647 \u0628\u0647\u200C\u0635\u0648\u0631\u062A PDF",
    print_hint = "\u062F\u0631 \u067E\u0646\u062C\u0631\u0647\u0654 \u0686\u0627\u067E \u0645\u0631\u0648\u0631\u06AF\u0631 \u0645\u06CC\u200C\u062A\u0648\u0627\u0646\u06CC\u062F \u0635\u0641\u062D\u0647 \u0631\u0627 \u0628\u0647\u200C\u0635\u0648\u0631\u062A PDF \u0630\u062E\u06CC\u0631\u0647 \u06A9\u0646\u06CC\u062F (Ctrl+P \u06CC\u0627 Cmd+P)",
    download_dataset = "\u0628\u0627\u0631\u06AF\u06CC\u0631\u06CC \u0647\u0645\u0647\u0654 \u062F\u0627\u062F\u0647\u200C\u0647\u0627",
    no_recommendations = "\u062A\u0648\u0635\u06CC\u0647\u200C\u0627\u06CC \u0645\u0648\u062C\u0648\u062F \u0646\u06CC\u0633\u062A.",
    report_failed = "\u06AF\u0632\u0627\u0631\u0634 \u0627\u06CC\u062C\u0627\u062F \u0646\u0634\u062F.",
    table_item = "\u067E\u0631\u0633\u0634",
    table_response = "\u067E\u0627\u0633\u062E",
    table_response_label = "\u0645\u0639\u0646\u0627\u06CC \u067E\u0627\u0633\u062E",
    table_correct = "\u067E\u0627\u0633\u062E \u062F\u0631\u0633\u062A",
    table_time = "\u0632\u0645\u0627\u0646 (\u062B\u0627\u0646\u06CC\u0647)"
  )
)


# Default wording of common background questions
DEMOGRAPHIC_QUESTIONS <- list(
  age = c(
    en = "What is your age?",
    de = "Wie alt sind Sie?",
    es = "\u00BFCu\u00E1ntos a\u00F1os tiene?",
    fr = "Quel \u00E2ge avez-vous ?",
    fa = "\u0633\u0646 \u0634\u0645\u0627 \u0686\u0642\u062F\u0631 \u0627\u0633\u062A\u061F"
  ),
  gender = c(
    en = "What is your gender?",
    de = "Welches Geschlecht haben Sie?",
    es = "\u00BFCu\u00E1l es su g\u00E9nero?",
    fr = "Quel est votre genre ?",
    fa = "\u062C\u0646\u0633\u06CC\u062A \u0634\u0645\u0627 \u0686\u06CC\u0633\u062A\u061F"
  ),
  education = c(
    en = "What is your highest level of education?",
    de = "Was ist Ihr h\u00F6chster Bildungsabschluss?",
    es = "\u00BFCu\u00E1l es su nivel de estudios m\u00E1s alto?",
    fr = "Quel est votre plus haut niveau d'\u00E9tudes ?",
    fa = "\u0628\u0627\u0644\u0627\u062A\u0631\u06CC\u0646 \u0645\u062F\u0631\u06A9 \u062A\u062D\u0635\u06CC\u0644\u06CC \u0634\u0645\u0627 \u0686\u06CC\u0633\u062A\u061F"
  ),
  country = c(
    en = "What is your country of residence?",
    de = "In welchem Land leben Sie?",
    es = "\u00BFEn qu\u00E9 pa\u00EDs vive?",
    fr = "Dans quel pays vivez-vous ?",
    fa = "\u062F\u0631 \u06A9\u062F\u0627\u0645 \u06A9\u0634\u0648\u0631 \u0632\u0646\u062F\u06AF\u06CC \u0645\u06CC\u200C\u06A9\u0646\u06CC\u062F\u061F"
  ),
  experience = c(
    en = "How many years of experience do you have?",
    de = "Wie viele Jahre Erfahrung haben Sie?",
    es = "\u00BFCu\u00E1ntos a\u00F1os de experiencia tiene?",
    fr = "Combien d'ann\u00E9es d'exp\u00E9rience avez-vous ?",
    fa = "\u0686\u0646\u062F \u0633\u0627\u0644 \u062A\u062C\u0631\u0628\u0647 \u062F\u0627\u0631\u06CC\u062F\u061F"
  ),
  role = c(
    en = "What is your primary role?",
    de = "Was ist Ihre haupts\u00E4chliche T\u00E4tigkeit?",
    es = "\u00BFCu\u00E1l es su funci\u00F3n principal?",
    fr = "Quelle est votre fonction principale ?",
    fa = "\u0646\u0642\u0634 \u0627\u0635\u0644\u06CC \u0634\u0645\u0627 \u0686\u06CC\u0633\u062A\u061F"
  )
)

# Their default answer options. The stored values are the same in every language.
DEMOGRAPHIC_OPTIONS <- list(
  gender = list(
    values = c(
      "female", "male", "non_binary", "prefer_not_to_say", "other"),
    en = c(
      "Female", "Male", "Non-binary", "Prefer not to say", "Other"),
    de = c(
      "Weiblich", "M\u00E4nnlich", "Nicht-bin\u00E4r", "Keine Angabe", "Andere"),
    es = c(
      "Femenino", "Masculino", "No binario", "Prefiero no decirlo", "Otro"),
    fr = c(
      "Femme", "Homme", "Non binaire", "Je pr\u00E9f\u00E8re ne pas r\u00E9pondre", "Autre"),
    fa = c(
      "\u0632\u0646", "\u0645\u0631\u062F",
      "\u063A\u06CC\u0631\u062F\u0648\u062F\u0648\u06CC\u06CC",
      "\u062A\u0631\u062C\u06CC\u062D \u0645\u06CC\u200C\u062F\u0647\u0645 \u0646\u06AF\u0648\u06CC\u0645",
      "\u0633\u0627\u06CC\u0631")
  ),
  education = list(
    values = c(
      "less_than_high_school", "high_school", "some_college", "bachelor", "master", "doctoral",
      "professional"),
    en = c(
      "Less than high school", "High school diploma", "Some college", "Bachelor's degree",
      "Master's degree", "Doctoral degree", "Professional degree"),
    de = c(
      "Kein Abitur", "Abitur oder gleichwertiger Abschluss", "Studium ohne Abschluss",
      "Bachelorabschluss", "Masterabschluss", "Promotion", "Staatsexamen"),
    es = c(
      "Sin bachillerato", "Bachillerato", "Estudios universitarios sin terminar", "Grado",
      "M\u00E1ster", "Doctorado", "T\u00EDtulo profesional"),
    fr = c(
      "Sans baccalaur\u00E9at", "Baccalaur\u00E9at",
      "\u00C9tudes sup\u00E9rieures sans dipl\u00F4me", "Licence", "Master", "Doctorat",
      "Dipl\u00F4me professionnel"),
    fa = c(
      "\u06A9\u0645\u062A\u0631 \u0627\u0632 \u062F\u06CC\u067E\u0644\u0645",
      "\u062F\u06CC\u067E\u0644\u0645",
      "\u062A\u062D\u0635\u06CC\u0644\u0627\u062A \u062F\u0627\u0646\u0634\u06AF\u0627\u0647\u06CC \u0646\u0627\u062A\u0645\u0627\u0645",
      "\u06A9\u0627\u0631\u0634\u0646\u0627\u0633\u06CC",
      "\u06A9\u0627\u0631\u0634\u0646\u0627\u0633\u06CC \u0627\u0631\u0634\u062F",
      "\u062F\u06A9\u062A\u0631\u06CC",
      "\u0645\u062F\u0631\u06A9 \u062D\u0631\u0641\u0647\u200C\u0627\u06CC")
  ),
  country = list(
    values = c(
      "DE", "US", "GB", "FR", "ES", "IT", "other"),
    en = c(
      "Germany", "United States", "United Kingdom", "France", "Spain", "Italy", "Other"),
    de = c(
      "Deutschland", "Vereinigte Staaten", "Vereinigtes K\u00F6nigreich", "Frankreich", "Spanien",
      "Italien", "Anderes Land"),
    es = c(
      "Alemania", "Estados Unidos", "Reino Unido", "Francia", "Espa\u00F1a", "Italia", "Otro"),
    fr = c(
      "Allemagne", "\u00C9tats-Unis", "Royaume-Uni", "France", "Espagne", "Italie", "Autre"),
    fa = c(
      "\u0622\u0644\u0645\u0627\u0646",
      "\u0627\u06CC\u0627\u0644\u0627\u062A \u0645\u062A\u062D\u062F\u0647",
      "\u0628\u0631\u06CC\u062A\u0627\u0646\u06CC\u0627", "\u0641\u0631\u0627\u0646\u0633\u0647",
      "\u0627\u0633\u067E\u0627\u0646\u06CC\u0627", "\u0627\u06CC\u062A\u0627\u0644\u06CC\u0627",
      "\u0633\u0627\u06CC\u0631")
  ),
  experience = list(
    values = c(
      "less_than_1", "1_to_3", "3_to_5", "5_to_10", "more_than_10"),
    en = c(
      "Less than 1 year", "1-3 years", "3-5 years", "5-10 years", "More than 10 years"),
    de = c(
      "Weniger als 1 Jahr", "1-3 Jahre", "3-5 Jahre", "5-10 Jahre", "Mehr als 10 Jahre"),
    es = c(
      "Menos de 1 a\u00F1o", "1-3 a\u00F1os", "3-5 a\u00F1os", "5-10 a\u00F1os",
      "M\u00E1s de 10 a\u00F1os"),
    fr = c(
      "Moins d'un an", "1-3 ans", "3-5 ans", "5-10 ans", "Plus de 10 ans"),
    fa = c(
      "\u06A9\u0645\u062A\u0631 \u0627\u0632 \u06F1 \u0633\u0627\u0644",
      "\u06F1 \u062A\u0627 \u06F3 \u0633\u0627\u0644",
      "\u06F3 \u062A\u0627 \u06F5 \u0633\u0627\u0644",
      "\u06F5 \u062A\u0627 \u06F1\u06F0 \u0633\u0627\u0644",
      "\u0628\u06CC\u0634 \u0627\u0632 \u06F1\u06F0 \u0633\u0627\u0644")
  ),
  role = list(
    values = c(
      "student", "researcher", "professional", "other"),
    en = c(
      "Student", "Researcher", "Professional", "Other"),
    de = c(
      "Studierende/r", "Forschende/r", "Berufst\u00E4tige/r", "Andere"),
    es = c(
      "Estudiante", "Investigador/a", "Profesional", "Otro"),
    fr = c(
      "\u00C9tudiant\u00B7e", "Chercheur\u00B7euse", "Professionnel\u00B7le", "Autre"),
    fa = c(
      "\u062F\u0627\u0646\u0634\u062C\u0648", "\u067E\u0698\u0648\u0647\u0634\u06AF\u0631",
      "\u0634\u0627\u063A\u0644", "\u0633\u0627\u06CC\u0631")
  )
)

#' Get Language Labels
#'
#' Retrieves all labels for a specific language
#'
#' @param language Language code (en, de, es, fr, fa)
#' @return List of language labels
#' @export
get_language_labels <- function(language = "en") {
  if (!is_supported_language(language)) {
    warning(paste0("Language '", language, "' not supported. Using English (en) as fallback."))
    language <- "en"
  }
  return(LANGUAGE_DICTIONARY[[language]])
}

#' Get Specific Label
#'
#' Retrieves a specific label for a given language
#'
#' @param label_key Label key to retrieve
#' @param language Language code (en, de, es, fr, fa)
#' @param fallback Fallback value if label not found
#' @return Label text
#' @keywords internal
get_label <- function(label_key, language = "en", fallback = NULL) {
  labels <- get_language_labels(language)
  result <- labels[[label_key]]

  if (is.null(result)) {
    if (!is.null(fallback)) {
      return(fallback)
    }
    # Return English fallback if available
    en_labels <- LANGUAGE_DICTIONARY[["en"]]
    return(en_labels[[label_key]] %||% label_key)
  }

  return(result)
}

#' List Supported Languages
#'
#' @return Vector of supported language codes
#' @export
list_supported_languages <- function() {
  return(names(LANGUAGE_DICTIONARY))
}

#' Validate Language Code
#'
#' @param language Language code to validate
#' @return Logical indicating if language is supported
#' @export
is_supported_language <- function(language) {
  return(language %in% names(LANGUAGE_DICTIONARY))
}

#' Get Language Name
#'
#' @param language_code Language code (en, de, es, fr, fa)
#' @return Full language name
#' @export
get_language_name <- function(language_code) {
  language_names <- list(
    en = "English",
    de = "Deutsch",
    es = "Espa\u00F1ol",
    fr = "Fran\u00E7ais",
    fa = "\u0641\u0627\u0631\u0633\u06CC"
  )
  return(language_names[[language_code]] %||% language_code)
}
