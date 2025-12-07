part of 'pages.dart';

class InternationalPage extends StatefulWidget {
  const InternationalPage({super.key});

  @override
  State<InternationalPage> createState() => _InternationalPageState();
}

class _InternationalPageState extends State<InternationalPage> {
  late HomeViewModel homeViewModel;
  final weightController = TextEditingController();
  
  // Courier Options
  final List<String> courierOptions = ["tiki", "pos", "jne", "expedito"]; 
  String selectedCourier = "tiki";

  // Origin (Indonesia)
  int? selectedProvinceOriginId;
  int? selectedCityOriginId;

  // Destination (Country)
  Country? selectedCountry; 

  @override
  void initState() {
    super.initState();
    homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
    
    // ONLY load Domestic data on start. 
    // DO NOT load Country list here (it will crash the API).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (homeViewModel.provinceList.status == Status.notStarted) {
        homeViewModel.getProvinceList();
      }
    });
  }

  @override
  void dispose() {
    weightController.dispose();
    super.dispose();
  }

  // --- SHOW SEARCH DIALOG ---
  void _showCountrySearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Cari Negara Tujuan"),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: "Ketik nama negara (min 3 huruf)...",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    // Only call API if 3+ characters
                    if (value.length >= 3) {
                      Provider.of<HomeViewModel>(context, listen: false)
                          .getCountryList(value);
                    }
                  },
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Consumer<HomeViewModel>(
                    builder: (context, vm, _) {
                      if (vm.countryList.status == Status.loading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (vm.countryList.data != null) {
                        return ListView.builder(
                          itemCount: vm.countryList.data!.length,
                          itemBuilder: (context, index) {
                            final country = vm.countryList.data![index];
                            return ListTile(
                              title: Text(country.countryName ?? "-"),
                              onTap: () {
                                // Select and Close Dialog
                                setState(() {
                                  selectedCountry = country;
                                });
                                Navigator.pop(context);
                              },
                            );
                          },
                        );
                      }
                      return const Center(child: Text("Silakan cari negara"));
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent, 
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. COURIER & WEIGHT
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedCourier,
                        decoration: const InputDecoration(
                          labelText: 'Kurir',
                          border: OutlineInputBorder(),
                        ),
                        items: courierOptions.map((c) {
                          return DropdownMenuItem(value: c, child: Text(c.toUpperCase()));
                        }).toList(),
                        onChanged: (v) => setState(() => selectedCourier = v!),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: weightController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Berat (gram)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 2. ORIGIN
                const Text("Origin (Indonesia)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                _buildProvinceDropdown(),
                const SizedBox(height: 16),
                _buildCityDropdown(),
                const SizedBox(height: 24),

                // 3. DESTINATION (Clickable Field)
                const Text("Destination (Country)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _showCountrySearchDialog(context),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.arrow_drop_down),
                    ),
                    child: Text(
                      selectedCountry?.countryName ?? "Pilih Negara Tujuan",
                      style: TextStyle(
                        color: selectedCountry == null ? Colors.grey : Colors.black,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // 4. BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _onCalculatePressed,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.blue[800],
                    ),
                    child: const Text("Hitung Ongkir Internasional", style: TextStyle(color: Colors.white)),
                  ),
                ),

                const SizedBox(height: 24),

                // 5. RESULTS LIST
                Consumer<HomeViewModel>(
                  builder: (context, vm, _) {
                    if (vm.internationalCostList.status == Status.loading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (vm.internationalCostList.status == Status.error) {
                      return Center(child: Text(vm.internationalCostList.message ?? "Error", style: const TextStyle(color: Colors.red)));
                    }
                    if (vm.internationalCostList.status == Status.completed) {
                      final costs = vm.internationalCostList.data ?? [];
                      if (costs.isEmpty) return const Center(child: Text("Data tidak tersedia"));
                      
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: costs.length,
                        itemBuilder: (context, index) {
                          return CardCostInternational(costs[index]);
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                )
              ],
            ),
          ),
          
          // Global Loading
          Consumer<HomeViewModel>(
            builder: (context, vm, _) => vm.isLoading 
              ? Container(color: Colors.black45, child: const Center(child: CircularProgressIndicator()))
              : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  // --- HELPERS ---

  void _onCalculatePressed() {
    if (selectedCityOriginId == null || selectedCountry == null || weightController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Mohon lengkapi Kota, Negara, dan Berat")),
      );
      return;
    }
    homeViewModel.checkInternationalShipmentCost(
      selectedCityOriginId.toString(),
      selectedCountry!.countryId!, 
      int.tryParse(weightController.text) ?? 1000,
      selectedCourier
    );
  }

  Widget _buildProvinceDropdown() {
    return Consumer<HomeViewModel>(
      builder: (context, vm, _) {
        final provinces = vm.provinceList.data ?? [];
        return DropdownButtonFormField<int>(
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Provinsi Asal', border: OutlineInputBorder()),
          value: selectedProvinceOriginId,
          items: provinces.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name!))).toList(),
          onChanged: (val) {
             setState(() {
               selectedProvinceOriginId = val;
               selectedCityOriginId = null; 
             });
             if (val != null) vm.getCityOriginList(val);
          },
        );
      },
    );
  }

  Widget _buildCityDropdown() {
    return Consumer<HomeViewModel>(
      builder: (context, vm, _) {
         final cities = vm.cityOriginList.data ?? [];
         final validValue = cities.any((c) => c.id == selectedCityOriginId) ? selectedCityOriginId : null;
         return DropdownButtonFormField<int>(
           isExpanded: true,
           decoration: const InputDecoration(labelText: 'Kota Asal', border: OutlineInputBorder()),
           value: validValue,
           items: cities.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name!))).toList(),
           onChanged: (val) => setState(() => selectedCityOriginId = val),
         );
      },
    );
  }
}