part of 'widgets.dart';

class CardCostInternational extends StatelessWidget {
  final CostInternational cost;
  const CardCostInternational(this.cost, {super.key});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID', 
      symbol: 'Rp', 
      decimalDigits: 0
    );

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.blue[800]!),
      ),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        leading: Icon(Icons.flight_takeoff, color: Colors.blue[800], size: 32),
        title: Text(
          "${cost.name} - ${cost.service}",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[800]),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              "Biaya: ${formatter.format(cost.cost)}",
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
            ),
            Text("Estimasi: ${cost.etd} ${cost.etd!.contains('Days') ? '' : 'Hari'}"),
            Text(
              "Currency: ${cost.currency}",
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}