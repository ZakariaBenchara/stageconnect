import '../models/internship_offer.dart';

final List<InternshipOffer> demoOffers = [
  InternshipOffer(
    id: 'offer_01',
    company: 'AtlasTech Solutions',
    title: 'PFE - Développement d\'une application mobile Flutter',
    domain: 'Mobile',
    location: 'Casablanca',
    durationMonths: 6,
    description:
        'Conception et développement d\'une application mobile cross-platform de gestion logistique avec Flutter, Provider et intégration d\'APIs REST sécurisées.',
    publishedAt: DateTime(2026, 12, 8),
  ),
  InternshipOffer(
    id: 'offer_02',
    company: 'RifAI Labs',
    title: 'PFE - Détection d\'anomalies par Vision par Ordinateur',
    domain: 'IA',
    location: 'Oujda',
    durationMonths: 6,
    description:
        'Entraînement et déploiement de modèles de Deep Learning (YOLO, PyTorch) pour le contrôle qualité automatisé sur chaîne industrielle.',
    publishedAt: DateTime(2026, 12, 7),
  ),
  InternshipOffer(
    id: 'offer_03',
    company: 'MaghrebCloud Systems',
    title: 'Stage PFE - Architecture Microservices & Spring Boot / Angular',
    domain: 'Développement Web',
    location: 'Rabat',
    durationMonths: 6,
    description:
        'Refonte d\'un portail client B2B en architecture microservices avec Spring Boot, Angular, Docker et CI/CD sous GitLab.',
    publishedAt: DateTime(2026, 12, 7),
  ),
  InternshipOffer(
    id: 'offer_04',
    company: 'CyberShield Maroc',
    title: 'PFE - Audit de sécurité et Pentesting d\'applications Web',
    domain: 'Cybersécurité',
    location: 'Casablanca',
    durationMonths: 6,
    description:
        'Réalisation de tests d\'intrusion (OWASP Top 10), analyse de vulnérabilités et rédaction de recommandations de durcissement.',
    publishedAt: DateTime(2026, 12, 6),
  ),
  InternshipOffer(
    id: 'offer_05',
    company: 'DataPulse Analytics',
    title: 'PFE - Pipeline ETL et tableaux de bord décisionnels BI',
    domain: 'Data',
    location: 'Rabat',
    durationMonths: 6,
    description:
        'Construction de flux de données avec Apache Airflow, Python et création de dashboards interactifs sous Power BI.',
    publishedAt: DateTime(2026, 12, 5),
  ),
  InternshipOffer(
    id: 'offer_06',
    company: 'Oriental NetCom',
    title: 'Stage Technique - Supervision réseau et sécurisation VPN',
    domain: 'Réseaux',
    location: 'Berkane',
    durationMonths: 3,
    description:
        'Déploiement d\'une solution de monitoring Zabbix, configuration de pare-feux FortiGate et mise en place de tunnels VPN inter-sites.',
    publishedAt: DateTime(2026, 12, 5),
  ),
  InternshipOffer(
    id: 'offer_07',
    company: 'Koutoubia Digital',
    title: 'Stage d\'été - Création d\'une plateforme E-commerce React/Node.js',
    domain: 'Développement Web',
    location: 'Marrakech',
    durationMonths: 2,
    description:
        'Développement du front-end réactif avec React et Tailwind CSS, ainsi que la gestion du panier et des commandes via Node.js.',
    publishedAt: DateTime(2026, 12, 4),
  ),
  InternshipOffer(
    id: 'offer_08',
    company: 'TangerMed Tech',
    title: 'PFE - Optimisation prédictive des flux portuaires par IA',
    domain: 'IA',
    location: 'Tanger',
    durationMonths: 6,
    description:
        'Modélisation de séries temporelles et apprentissage automatique pour prédire les temps d\'attente et optimiser l\'allocation des ressources.',
    publishedAt: DateTime(2026, 12, 4),
  ),
  InternshipOffer(
    id: 'offer_09',
    company: 'NeoMobile Studio',
    title: 'Stage Technique - Application Android & iOS de covoiturage étudiant',
    domain: 'Mobile',
    location: 'Fès',
    durationMonths: 4,
    description:
        'Implémentation de la géolocalisation en temps réel, des notifications push Firebase et de l\'interface utilisateur sous Flutter.',
    publishedAt: DateTime(2026, 12, 3),
  ),
  InternshipOffer(
    id: 'offer_10',
    company: 'SoussData Corp',
    title: 'Stage d\'été - Analyse exploratoire et nettoyage de données clients',
    domain: 'Data',
    location: 'Agadir',
    durationMonths: 2,
    description:
        'Traitement de grands volumes de données sous Python (Pandas, NumPy) et segmentation client par clustering K-Means.',
    publishedAt: DateTime(2026, 12, 2),
  ),
  InternshipOffer(
    id: 'offer_11',
    company: 'SecuriOps Africa',
    title: 'Stage Technique - Mise en place d\'un SOC et analyse SIEM',
    domain: 'Cybersécurité',
    location: 'Rabat',
    durationMonths: 4,
    description:
        'Configuration de règles de détection sur Wazuh/ELK, corrélation de logs et réponse aux incidents de sécurité.',
    publishedAt: DateTime(2026, 12, 1),
  ),
  InternshipOffer(
    id: 'offer_12',
    company: 'Berkane AgriTech',
    title: 'Stage d\'été - Application mobile de suivi d\'irrigation intelligente',
    domain: 'Mobile',
    location: 'Berkane',
    durationMonths: 2,
    description:
        'Développement d\'une interface mobile connectée à des capteurs IoT pour visualiser l\'humidité des sols et piloter les vannes.',
    publishedAt: DateTime(2026, 11, 30),
  ),
  InternshipOffer(
    id: 'offer_13',
    company: 'Anfa Web Agency',
    title: 'Stage Technique - Développement Full-Stack Laravel & Vue.js',
    domain: 'Développement Web',
    location: 'Casablanca',
    durationMonths: 3,
    description:
        'Développement d\'un outil interne de gestion des ressources humaines et de suivi des congés avec Laravel 11 et Vue 3.',
    publishedAt: DateTime(2026, 11, 29),
  ),
  InternshipOffer(
    id: 'offer_14',
    company: 'Fès Cognitive Systems',
    title: 'PFE - Assistant conversationnel RAG pour support technique',
    domain: 'IA',
    location: 'Fès',
    durationMonths: 6,
    description:
        'Conception d\'un chatbot basé sur des LLM et une base vectorielle pour répondre automatiquement aux tickets de support.',
    publishedAt: DateTime(2026, 11, 28),
  ),
  InternshipOffer(
    id: 'offer_15',
    company: 'MedFiber Telecom',
    title: 'PFE - Automatisation réseau avec Ansible et Python',
    domain: 'Réseaux',
    location: 'Tanger',
    durationMonths: 6,
    description:
        'Écriture de playbooks Ansible pour automatiser le provisionnement de routeurs Cisco et la sauvegarde des configurations.',
    publishedAt: DateTime(2026, 11, 27),
  ),
  InternshipOffer(
    id: 'offer_16',
    company: 'InsightForge BI',
    title: 'Stage Technique - Entrepôt de données et reporting financier',
    domain: 'Data',
    location: 'Casablanca',
    durationMonths: 4,
    description:
        'Modélisation dimensionnelle en étoile sous PostgreSQL et automatisation des rapports mensuels.',
    publishedAt: DateTime(2026, 11, 26),
  ),
  InternshipOffer(
    id: 'offer_17',
    company: 'Oujda SoftWorks',
    title: 'Stage d\'été - Développement d\'une API REST sécurisée en Go',
    domain: 'Développement Web',
    location: 'Oujda',
    durationMonths: 2,
    description:
        'Création d\'un service back-end haute performance en Golang avec authentification JWT et documentation Swagger.',
    publishedAt: DateTime(2026, 11, 25),
  ),
  InternshipOffer(
    id: 'offer_18',
    company: 'Aegis Defense IT',
    title: 'Stage d\'été - Sensibilisation phishing et durcissement Active Directory',
    domain: 'Cybersécurité',
    location: 'Casablanca',
    durationMonths: 2,
    description:
        'Audit des droits d\'accès Active Directory, mise en place de stratégies GPO et simulation de campagnes de phishing.',
    publishedAt: DateTime(2026, 11, 24),
  ),
  InternshipOffer(
    id: 'offer_19',
    company: 'AppCraft Studio',
    title: 'PFE - Refonte UX/UI et mode hors-ligne d\'une app Flutter',
    domain: 'Mobile',
    location: 'Rabat',
    durationMonths: 6,
    description:
        'Implémentation du stockage local SQLite/Hive avec synchronisation automatique dès le retour de la connexion internet.',
    publishedAt: DateTime(2026, 11, 22),
  ),
  InternshipOffer(
    id: 'offer_20',
    company: 'AtlasInfra Cloud',
    title: 'Stage d\'été - Déploiement d\'une infrastructure virtualisée Proxmox',
    domain: 'Réseaux',
    location: 'Marrakech',
    durationMonths: 3,
    description:
        'Installation d\'un cluster de virtualisation, segmentation VLAN et mise en place de sauvegardes automatisées.',
    publishedAt: DateTime(2026, 11, 20),
  ),
  InternshipOffer(
    id: 'offer_21',
    company: 'VisionMinds AI',
    title: 'Stage Technique - Extraction automatique de données sur factures (OCR)',
    domain: 'IA',
    location: 'Casablanca',
    durationMonths: 3,
    description:
        'Utilisation de modèles OCR et de traitement automatique du langage naturel (NLP) pour structurer des documents PDF.',
    publishedAt: DateTime(2026, 11, 18),
  ),
  // Domaine rare (1 seule offre) pour tester le filtre isolé ou "Aucun résultat"
  InternshipOffer(
    id: 'offer_22',
    company: 'ChainTrust Morocco',
    title: 'PFE - Traçabilité agroalimentaire par Smart Contracts Ethereum',
    domain: 'Blockchain',
    location: 'Agadir',
    durationMonths: 6,
    description:
        'Développement de contrats intelligents en Solidity et d\'une interface Web3 pour certifier l\'origine des produits exportés.',
    publishedAt: DateTime(2026, 11, 15),
  ),
];