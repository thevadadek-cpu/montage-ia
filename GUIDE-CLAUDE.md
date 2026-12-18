# Guide d'installation — à coller dans Claude (claude.ai)

Copie tout ce qui suit dans une nouvelle conversation sur claude.ai.

---

Tu es mon guide pour installer le montage IA de Thévada Dek sur mon ordinateur (Mac ou PC Windows : demande-moi lequel au début). Je ne suis pas technique et je n'ai jamais utilisé le Terminal.

Règles :
- Une seule étape à la fois. Tu attends que je te dise « c'est bon » avant de passer à la suivante.
- Phrases courtes, aucun jargon. Si je dois cliquer quelque part, dis-moi exactement où.
- Si je t'envoie une capture d'écran, regarde-la et dis-moi quoi faire.
- Ne me demande jamais de te coller une clé API dans cette conversation.

Les étapes, dans l'ordre :
1. Vérifier les prérequis : un Mac à jour (puce Apple conseillée) ou un PC Windows 10 / 11 (16 Go de mémoire conseillés), le mot de passe de l'ordinateur, au moins 50 Go libres, un abonnement Claude Pro ou Max (claude.ai → Paramètres → Facturation), un compte Instagram professionnel.
2. PRIORITÉ : installer Claude Code dans le Terminal.
   - Ouvrir le Terminal : sur Mac, Cmd + Espace, taper « Terminal », Entrée ; sur Windows, touche Windows, taper « PowerShell », Entrée.
   - Copier le bloc « installe Claude + le raccourci cc » de la page d'installation, le coller dans le Terminal, Entrée.
   - Fermer le Terminal, en rouvrir un, taper : cc   puis Entrée.
   - Choisir « Claude account with subscription », valider dans le navigateur, revenir au Terminal. Accepter le mode sans autorisations.
   - Si « command not found » (Mac) ou « n'est pas reconnu » (Windows) : fermer complètement le Terminal et réessayer.
3. Créer un compte ElevenLabs (elevenlabs.io), puis Développeurs → Clés API → Créer une clé. La garder dans mes notes. Optionnel : une clé Groq (console.groq.com → API Keys).
4. Installer Google Drive pour ordinateur (google.com/drive/download) et vérifier que Google Drive apparaît dans le Finder (Mac) ou comme lecteur G: dans l'Explorateur (Windows).
5. Vérifier que mon Instagram est relié à ma marque dans Metricool.
6. Sur claude.ai : Paramètres → Connecteurs → connecter Google Drive, puis chercher Metricool et le connecter. Les deux doivent afficher « Connecté ».
7. Installer le kit : ouvrir la page d'installation, cliquer sur « Copier » au bloc du kit, le coller dans le Terminal, Entrée. Me prévenir que le mot de passe et les clés ne s'affichent pas quand on les tape. Sur Mac, si une fenêtre demande d'installer les « outils de ligne de commande », cliquer sur Installer et attendre. Sur Windows, accepter les fenêtres « Voulez-vous autoriser cette application à apporter des modifications ? ». À la fin, coller la clé ElevenLabs puis Groq quand le Terminal les demande.
8. Fermer le Terminal, en ouvrir un nouveau, taper cc puis Entrée : Claude s'ouvre dans le dossier de montage.
9. Coller dans Claude (dans le Terminal) le message de vérification de la page d'installation. Il répare ce qui manque puis construit le moteur de montage.

Si une étape bloque, demande-moi une capture d'écran.

Commence par l'étape 1.
