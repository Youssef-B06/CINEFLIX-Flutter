import 'package:flutter/material.dart';
import '../models/user.dart';
import 'login_page.dart';
import 'movies_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  User? currentUser;
  String? subscription;

  bool get isAuthenticated =>
      currentUser != null && subscription != null;

  final Color red = const Color(0xFFE50914);
  final Color dark = const Color(0xFF0B1120);

  // LOGIN
  Future<void> openLogin() async {
    User? newUser;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LoginPage(
          onLogin: (user) {
            newUser = user;
          },
        ),
      ),
    );

    if (!mounted || newUser == null) return;

    final plan = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => const _SubscriptionPage(),
      ),
    );

    if (!mounted || plan == null) return;

    setState(() {
      currentUser = newUser;
      subscription = plan;
    });
  }

  // MODIFIER ABONNEMENT
  Future<void> changeSubscription() async {
    final plan = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => _SubscriptionPage(
          currentPlan: subscription,
        ),
      ),
    );

    if (!mounted || plan == null) return;

    setState(() {
      subscription = plan;
    });
  }

  // DECONNEXION
  void logout() {
    setState(() {
      currentUser = null;
      subscription = null;
    });
  }

  // ACCUEIL
  Widget welcomePage() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF172033),
            Color(0xFF0B1120),
          ],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF172033),
                  border: Border.all(
                    color: red,
                    width: 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x44E50914),
                      blurRadius: 35,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.movie_creation_outlined,
                  size: 75,
                  color: red,
                ),
              ),

              const SizedBox(height: 30),

              Text(
                'CINEFLIX',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 5,
                  color: red,
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'Bienvenue dans votre univers cinéma',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                'Explorez des milliers de films, '
                    'découvrez les mieux notés et créez '
                    'votre propre collection.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 16,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 35),

              SizedBox(
                width: 270,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: openLogin,
                  icon: const Icon(Icons.login),
                  label: const Text(
                    'Se connecter',
                    style: TextStyle(fontSize: 17),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                'Découvrez. Explorez. Vibrez.',
                style: TextStyle(
                  color: Colors.white38,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // DRAWER
  Widget buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF111827),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          if (isAuthenticated)
            UserAccountsDrawerHeader(
              accountName: Text(currentUser!.name),
              accountEmail: Text(currentUser!.email),

              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  currentUser!.getInitials(),
                  style: TextStyle(
                    color: red,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFE50914),
                    Color(0xFF641220),
                  ],
                ),
              ),
            )
          else
            DrawerHeader(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.movie_creation_outlined,
                    color: red,
                    size: 60,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'CINEFLIX',
                    style: TextStyle(
                      color: red,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: Text(
              isAuthenticated ? 'Catalogue' : 'Accueil',
            ),
            onTap: () {
              Navigator.pop(context);
            },
          ),

          if (isAuthenticated) ...[
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Mon profil'),
              subtitle: Text(currentUser!.email),
              onTap: () {
                Navigator.pop(context);

                showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Mon profil'),
                    content: Text(
                      'Nom : ${currentUser!.name}\n'
                          'Email : ${currentUser!.email}\n'
                          'Abonnement : $subscription',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                        },
                        child: const Text('Fermer'),
                      ),
                    ],
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(
                Icons.workspace_premium,
                color: Colors.amber,
              ),
              title: const Text('Mon abonnement'),
              subtitle: Text(subscription ?? ''),
              onTap: () {
                Navigator.pop(context);
                changeSubscription();
              },
            ),

            const Divider(),

            ListTile(
              leading: const Icon(
                Icons.logout,
                color: Colors.redAccent,
              ),
              title: const Text('Déconnexion'),
              onTap: () {
                Navigator.pop(context);
                logout();
              },
            ),
          ] else
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Connexion'),
              onTap: () {
                Navigator.pop(context);
                openLogin();
              },
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: dark,

      appBar: AppBar(
        title: Text(
          'CINEFLIX',
          style: TextStyle(
            color: red,
            fontSize: 25,
            letterSpacing: 3,
            fontWeight: FontWeight.w900,
          ),
        ),

        actions: [
          if (isAuthenticated)
            Padding(
              padding: const EdgeInsets.only(right: 15),
              child: CircleAvatar(
                backgroundColor: const Color(0xFF641220),
                child: Text(
                  currentUser!.getInitials(),
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),

      drawer: buildDrawer(),

      body: isAuthenticated
          ? const MoviesPage()
          : welcomePage(),
    );
  }
}

// PAGE ABONNEMENT INTEGREE
class _SubscriptionPage extends StatefulWidget {
  final String? currentPlan;

  const _SubscriptionPage({
    this.currentPlan,
  });

  @override
  State<_SubscriptionPage> createState() =>
      _SubscriptionPageState();
}

class _SubscriptionPageState
    extends State<_SubscriptionPage> {

  late String selectedPlan;

  final Color red = const Color(0xFFE50914);

  final plans = const [
    {
      'name': 'Essential',
      'price': '0',
      'description': 'Découvrez le catalogue',
    },
    {
      'name': 'Premium',
      'price': '39',
      'description': 'Notre formule recommandée',
    },
    {
      'name': 'Ultimate',
      'price': '69',
      'description': 'Notre formule exclusive',
    },
  ];

  @override
  void initState() {
    super.initState();
    selectedPlan = widget.currentPlan ?? 'Premium';
  }

  Widget planCard(Map<String, String> plan) {
    final name = plan['name']!;
    final selected = selectedPlan == name;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPlan = name;
        });
      },

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),

        decoration: BoxDecoration(
          color: const Color(0xFF172033),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? red : Colors.white12,
            width: selected ? 2 : 1,
          ),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Icon(
                  selected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: selected ? red : Colors.white38,
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              '${plan['price']} DH / mois',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              plan['description']!,
              style: const TextStyle(
                color: Colors.white54,
              ),
            ),

            const SizedBox(height: 15),

            const Row(
              children: [
                Icon(Icons.check, color: Colors.greenAccent),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Catalogue complet TMDB'),
                ),
              ],
            ),

            const SizedBox(height: 6),

            const Row(
              children: [
                Icon(Icons.check, color: Colors.greenAccent),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Recherche et favoris'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'CINEFLIX',
          style: TextStyle(
            color: red,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 500,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                Icon(
                  Icons.workspace_premium,
                  size: 75,
                  color: red,
                ),

                const SizedBox(height: 15),

                const Text(
                  'Choisissez votre formule',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Votre passion du cinéma commence ici.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white54,
                  ),
                ),

                const SizedBox(height: 25),

                ...plans.map(planCard),

                const SizedBox(height: 10),

                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, selectedPlan);
                  },
                  child: Text(
                    'Continuer avec $selectedPlan',
                  ),
                ),

                const SizedBox(height: 15),

                const Text(
                  'Abonnement de démonstration. '
                      'Aucun paiement réel.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white38,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}