import 'package:flutter/material.dart';

class SubscriptionPage extends StatefulWidget {

  final String? currentPlan;

  const SubscriptionPage({
    super.key,
    this.currentPlan,
  });

  @override
  State<SubscriptionPage> createState() =>
      _SubscriptionPageState();
}

class _SubscriptionPageState
    extends State<SubscriptionPage> {

  late String selectedPlan;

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
    final isSelected = selectedPlan == name;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPlan = name;
        });
      },

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: const Color(0xFF172033),

          borderRadius: BorderRadius.circular(16),

          border: Border.all(
            color: isSelected
                ? const Color(0xFFE50914)
                : Colors.white12,

            width: isSelected ? 2 : 1,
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
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const Spacer(),

                Icon(
                  isSelected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,

                  color: isSelected
                      ? const Color(0xFFE50914)
                      : Colors.white38,
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text(
              '${plan['price']} DH / mois',

              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              plan['description']!,
              style: const TextStyle(
                color: Colors.white60,
              ),
            ),

            const SizedBox(height: 12),

            const Row(
              children: [
                Icon(
                  Icons.check,
                  color: Colors.greenAccent,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Catalogue complet TMDB'),
                ),
              ],
            ),

            const SizedBox(height: 5),

            const Row(
              children: [
                Icon(
                  Icons.check,
                  color: Colors.greenAccent,
                ),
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
        title: const Text(
          'CINEFLIX',
          style: TextStyle(
            color: Color(0xFFE50914),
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
              crossAxisAlignment:
              CrossAxisAlignment.stretch,

              children: [

                const Icon(
                  Icons.workspace_premium,
                  size: 75,
                  color: Color(0xFFE50914),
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
                    Navigator.pop(
                      context,
                      selectedPlan,
                    );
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