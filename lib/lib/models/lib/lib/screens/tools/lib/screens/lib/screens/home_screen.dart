import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../models/tool_item.dart';
import '../services/ad_free_service.dart';
import 'ads_free_screen.dart';
import 'tools/simple_tools.dart';

class HomeScreen extends StatefulWidget {
  final AdFreeService adFreeService;
  final bool isDarkMode;
  final ValueChanged<bool> onToggleDarkMode;

  const HomeScreen({
    super.key,
    required this.adFreeService,
    required this.isDarkMode,
    required this.onToggleDarkMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'Basic';
  BannerAd? _bannerAd;

  final List<String> _categories = ['Basic', 'Editors', 'Office', 'Extras'];

  late final List<ToolItem> _tools = [
    ToolItem(
      id: 'random',
      name: 'Random',
      category: 'Basic',
      icon: Icons.shuffle,
      color: Colors.purple,
      builder: (_) => const RandomPickerScreen(),
    ),
    ToolItem(
      id: 'word_counter',
      name: 'Word Counter',
      category: 'Office',
      icon: Icons.text_fields,
      color: Colors.blue,
      builder: (_) => const TextCounterScreen(),
    ),
    const ToolItem(
      id: 'file_locker',
      name: 'File Locker',
      category: 'Basic',
      icon: Icons.folder_special,
      color: Colors.teal,
    ),
    const ToolItem(
      id: 'photo_editor',
      name: 'Photo Editor',
      category: 'Editors',
      icon: Icons.photo_size_select_actual,
      color: Colors.orange,
    ),
    const ToolItem(
      id: 'flashlight',
      name: 'Strobe Light',
      category: 'Extras',
      icon: Icons.flashlight_on,
      color: Colors.amber,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  void _loadBanner() {
    if (widget.adFreeService.isAdFree) return;
    _bannerAd = BannerAd(
      adUnitId: AdFreeService.testBannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdFailedToLoad: (ad, _) => ad.dispose(),
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  void _openTool(ToolItem tool) {
    if (tool.builder != null) {
      Navigator.push(context, MaterialPageRoute(builder: tool.builder!));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${tool.name} coming soon!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _tools.where((t) {
      final matchesSearch = t.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCat = _searchQuery.isNotEmpty || t.category == _selectedCategory;
      return matchesSearch && matchesCat;
    }).toList();

    return AnimatedBuilder(
      animation: widget.adFreeService,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('All tools', style: TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.tune),
                onSelected: (val) {
                  if (val == 'ads_free') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdsFreeScreen(adFreeService: widget.adFreeService),
                      ),
                    );
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    enabled: false,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Dark Mode'),
                        Switch(
                          value: widget.isDarkMode,
                          onChanged: (v) {
                            Navigator.pop(context);
                            widget.onToggleDarkMode(v);
                          },
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'ads_free',
                    child: ListTile(
                      leading: Icon(Icons.check_circle_outline),
                      title: Text('Ads Free'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Search for tools..',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (val) => setState(() => _searchQuery = val),
                    ),
                    const SizedBox(height: 20),
                    const Text('Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 260,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 90,
                            child: ListView.builder(
                              itemCount: _categories.length,
                              itemBuilder: (_, idx) {
                                final cat = _categories[idx];
                                final selected = cat == _selectedCategory;
                                return ListTile(
                                  dense: true,
                                  selected: selected,
                                  title: Text(
                                    cat,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                  onTap: () => setState(() => _selectedCategory = cat),
                                );
                              },
                            ),
                          ),
                          const VerticalDivider(width: 1),
                          Expanded(
                            child: GridView.builder(
                              padding: const EdgeInsets.all(8),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 1.05,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                              ),
                              itemCount: filtered.length,
                              itemBuilder: (_, i) {
                                final tool = filtered[i];
                                return InkWell(
                                  onTap: () => _openTool(tool),
                                  borderRadius: BorderRadius.circular(14),
                                  child: Card(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(tool.icon, size: 32, color: tool.color),
                                        const SizedBox(height: 8),
                                        Text(tool.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            const Icon(Icons.verified, color: Colors.green, size: 36),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Get 2 Days of Premium', style: TextStyle(fontWeight: FontWeight.bold)),
                                  Text(
                                    'Remaining : ${widget.adFreeService.remainingDays} Days Ads Free',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AdsFreeScreen(adFreeService: widget.adFreeService),
                                  ),
                                );
                              },
                              child: const Text('WATCH AD'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!widget.adFreeService.isAdFree && _bannerAd != null)
                SizedBox(
                  width: _bannerAd!.size.width.toDouble(),
                  height: _bannerAd!.size.height.toDouble(),
                  child: AdWidget(ad: _bannerAd!),
                ),
            ],
          ),
        );
      },
    );
  }
}
