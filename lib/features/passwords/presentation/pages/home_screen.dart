import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/tech_background.dart';
import '../../../../core/theme/glassmorphic_card.dart';
import '../../../../core/animations/page_transitions.dart';
import '../../../settings/presentation/pages/settings_screen.dart';
import '../../data/models/password_model.dart';
import '../providers/home_provider.dart';
import '../widgets/add_password_sheet.dart';
import '../../../../core/theme/neon_text_field.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddPasswordSheet(),
    );
  }

  void _showAccountsDialog(Category category, PlatformItem platform) {
    final Set<int> visiblePasswordIndices = {};
    final Set<AccountInfo> selectedAccounts = {};
    bool isSelectAll = false;
    bool isSelectionMode = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppTheme.backgroundColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppTheme.secondaryAccent, width: 2),
              ),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      platform.title,
                      style: AppTheme.displayLarge.copyWith(fontSize: 20, color: AppTheme.secondaryAccent),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (selectedAccounts.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () {
                        for (var acc in selectedAccounts.toList()) {
                          context.read<HomeProvider>().deleteAccount(category, platform, acc);
                        }
                        selectedAccounts.clear();
                        isSelectionMode = false;
                        isSelectAll = false;
                        setDialogState(() {});
                        if (platform.accounts.isEmpty) {
                          Navigator.pop(context);
                        }
                      },
                    ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: platform.accounts.isEmpty 
                ? const Text('Kayıtlı hesap yok.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54))
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isSelectionMode)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                setDialogState(() {
                                  if (isSelectAll) {
                                    selectedAccounts.clear();
                                    isSelectAll = false;
                                    isSelectionMode = false;
                                  } else {
                                    selectedAccounts.addAll(platform.accounts);
                                    isSelectAll = true;
                                  }
                                });
                              },
                              child: Text(isSelectAll ? 'Seçimi Temizle' : 'Tümünü Seç', style: const TextStyle(color: AppTheme.primaryAccent)),
                            ),
                          ],
                        ),
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: platform.accounts.length,
                          separatorBuilder: (context, index) => const Divider(color: AppTheme.glassBorderColor),
                          itemBuilder: (context, idx) {
                            final acc = platform.accounts[idx];
                            final isVisible = visiblePasswordIndices.contains(idx);
                            final isSelected = selectedAccounts.contains(acc);
                            
                            return Dismissible(
                              key: UniqueKey(),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: Colors.redAccent,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                child: const Icon(Icons.delete, color: Colors.white),
                              ),
                              confirmDismiss: (direction) async {
                                return await showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      backgroundColor: AppTheme.backgroundColor,
                                      title: const Text('Silme Onayı', style: TextStyle(color: Colors.redAccent)),
                                      content: const Text('Bu hesabı silmek istediğinize emin misiniz?', style: TextStyle(color: Colors.white)),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('İPTAL', style: TextStyle(color: Colors.white))),
                                        TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('SİL', style: TextStyle(color: Colors.redAccent))),
                                      ],
                                    );
                                  },
                                );
                              },
                              onDismissed: (direction) {
                                context.read<HomeProvider>().deleteAccount(category, platform, acc);
                                selectedAccounts.remove(acc);
                                setDialogState(() {});
                                if (platform.accounts.isEmpty) {
                                  Navigator.pop(context);
                                }
                              },
                              child: ListTile(
                                onLongPress: () {
                                  if (!isSelectionMode) {
                                    setDialogState(() {
                                      isSelectionMode = true;
                                      selectedAccounts.add(acc);
                                    });
                                  }
                                },
                                onTap: () {
                                  if (isSelectionMode) {
                                    setDialogState(() {
                                      if (isSelected) {
                                        selectedAccounts.remove(acc);
                                        isSelectAll = false;
                                        if (selectedAccounts.isEmpty) {
                                          isSelectionMode = false;
                                        }
                                      } else {
                                        selectedAccounts.add(acc);
                                      }
                                    });
                                  }
                                },
                                leading: isSelectionMode ? Checkbox(
                                  value: isSelected,
                                  activeColor: AppTheme.primaryAccent,
                                  checkColor: Colors.black,
                                  side: const BorderSide(color: Colors.white54),
                                  onChanged: (val) {
                                    setDialogState(() {
                                      if (val == true) {
                                        selectedAccounts.add(acc);
                                      } else {
                                        selectedAccounts.remove(acc);
                                        isSelectAll = false;
                                        if (selectedAccounts.isEmpty) {
                                          isSelectionMode = false;
                                        }
                                      }
                                    });
                                  },
                                ) : null,
                                title: Text(
                                  acc.username, 
                                  style: AppTheme.labelLarge,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  isVisible ? acc.password : '••••••••',
                                  style: isVisible ? AppTheme.bodyMedium : AppTheme.bodyMedium.copyWith(letterSpacing: 2, fontSize: 16),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        isVisible ? Icons.visibility_off : Icons.visibility,
                                        color: AppTheme.primaryAccent,
                                      ),
                                      onPressed: () {
                                        setDialogState(() {
                                          if (isVisible) {
                                            visiblePasswordIndices.remove(idx);
                                          } else {
                                            visiblePasswordIndices.add(idx);
                                          }
                                        });
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.copy, color: AppTheme.primaryAccent),
                                      onPressed: () async {
                                        await Clipboard.setData(ClipboardData(text: acc.password));
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Şifre panoya kopyalandı!')),
                                          );
                                        }
                                      },
                                    ),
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
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _showAddAccountDialog(category, platform);
                  },
                  child: const Text('YENİ HESAP EKLE', style: TextStyle(color: AppTheme.primaryAccent)),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('KAPAT', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddAccountDialog(Category category, PlatformItem platform) {
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppTheme.primaryAccent, width: 2),
          ),
          title: Text(
            '${platform.title}\nYeni Hesap Ekle',
            style: AppTheme.displayLarge.copyWith(fontSize: 20, color: AppTheme.primaryAccent),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NeonTextField(
                controller: usernameController,
                labelText: 'Kullanıcı Adı',
                hintText: 'Kullanıcı adını girin',
              ),
              const SizedBox(height: 16),
              NeonTextField(
                controller: passwordController,
                labelText: 'Şifre',
                hintText: 'Şifrenizi girin',
                isPassword: true,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _showAccountsDialog(category, platform);
              },
              child: const Text('İPTAL', style: TextStyle(color: Colors.white)),
            ),
            TextButton(
              onPressed: () {
                final username = usernameController.text.trim();
                final password = passwordController.text.trim();
                if (username.isNotEmpty && password.isNotEmpty) {
                  platform.accounts.add(AccountInfo(username: username, password: password));
                  context.read<HomeProvider>().addOrUpdateCategory(category);
                  
                  Navigator.pop(context);
                  _showAccountsDialog(category, platform);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Lütfen tüm alanları doldurun!')),
                  );
                }
              },
              child: const Text('KAYDET', style: TextStyle(color: AppTheme.primaryAccent)),
            ),
          ],
        );
      },
    );
  }

  void _showPlatformOptions(Category category, PlatformItem platform) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.backgroundColor,
          title: Text(platform.title, style: const TextStyle(color: Colors.white)),
          content: const Text('Bu platformu silmek istediğinize emin misiniz?', style: TextStyle(color: Colors.white70)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('İPTAL', style: TextStyle(color: Colors.white))),
            TextButton(
              onPressed: () {
                context.read<HomeProvider>().deletePlatform(category, platform);
                Navigator.pop(context);
              }, 
              child: const Text('SİL', style: TextStyle(color: Colors.redAccent))
            ),
          ],
        );
      }
    );
  }

  Widget _buildSearchResults(HomeProvider provider) {
    final results = provider.searchResults;
    if (results.isEmpty) {
      return Center(
        child: Text('Sonuç bulunamadı.', style: AppTheme.bodyMedium.copyWith(color: Colors.white54)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final cat = results[index]['category'] as Category;
        final plat = results[index]['platform'] as PlatformItem;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: GlassmorphicCard(
            onTap: () => _showAccountsDialog(cat, plat),
            onLongPress: () => _showPlatformOptions(cat, plat),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(plat.title, style: AppTheme.labelLarge),
              subtitle: Text('${cat.name} • ${plat.accounts.length} Hesap', style: AppTheme.bodyMedium.copyWith(color: Colors.white70)),
              trailing: const Icon(Icons.chevron_right, color: AppTheme.primaryAccent),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryContent(Category currentCategory) {
    if (currentCategory.platforms.isEmpty) {
      return Center(
        child: Text(
          'Bu kategoride henüz şifre yok.\nYeni bir şifre eklemek için \'+\' butonuna basın.',
          textAlign: TextAlign.center,
          style: AppTheme.bodyMedium.copyWith(color: Colors.white54),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.5,
      ),
      itemCount: currentCategory.platforms.length,
      itemBuilder: (context, index) {
        final platform = currentCategory.platforms[index];
        return GlassmorphicCard(
          onTap: () => _showAccountsDialog(currentCategory, platform),
          onLongPress: () => _showPlatformOptions(currentCategory, platform),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                platform.title,
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '${platform.accounts.length} Hesap',
                style: AppTheme.labelLarge.copyWith(
                  color: AppTheme.primaryAccent,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, provider, child) {
        final isSearching = provider.searchQuery.isNotEmpty;
        final currentCategory = provider.currentCategory;

        return Scaffold(
          body: TechBackground(
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  // App Bar / Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Şifrelerim', style: AppTheme.displayLarge.copyWith(fontSize: 28)),
                        IconButton(
                          icon: const Icon(Icons.settings, color: Colors.white, size: 28),
                          onPressed: () {
                            Navigator.push(context, PageTransitions.slideUpRoute(const SettingsScreen()));
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: TextField(
                      controller: _searchController,
                      onChanged: provider.setSearchQuery,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Şifrelerde ara...',
                        hintStyle: const TextStyle(color: Colors.white54),
                        prefixIcon: const Icon(Icons.search, color: AppTheme.primaryAccent),
                        suffixIcon: isSearching ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.white54),
                          onPressed: () {
                            _searchController.clear();
                            provider.setSearchQuery('');
                            FocusScope.of(context).unfocus();
                          },
                        ) : null,
                        filled: true,
                        fillColor: AppTheme.glassCardColor,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: AppTheme.glassBorderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: AppTheme.primaryAccent),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Category Tabs
                  if (!isSearching && provider.categories.isNotEmpty)
                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: provider.categories.length,
                        itemBuilder: (context, index) {
                          final category = provider.categories[index];
                          final isSelected = index == provider.selectedCategoryIndex;
                          
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: InkWell(
                              onTap: () => provider.selectCategory(index),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppTheme.primaryAccent : AppTheme.glassCardColor,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected ? AppTheme.primaryAccent : AppTheme.glassBorderColor,
                                  ),
                                ),
                                child: Text(
                                  category.name,
                                  style: TextStyle(
                                    color: isSelected ? Colors.black : Colors.white,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  
                  const SizedBox(height: 16),
                  
                  // Main Content
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: isSearching 
                            ? KeyedSubtree(key: const ValueKey('search'), child: _buildSearchResults(provider))
                            : (currentCategory == null 
                                ? Center(
                                    key: const ValueKey('empty'),
                                    child: Text(
                                      'Henüz şifre eklemediniz.\nYeni bir şifre eklemek için \'+\' butonuna basın.',
                                      textAlign: TextAlign.center,
                                      style: AppTheme.bodyMedium.copyWith(color: Colors.white54),
                                    ),
                                  )
                                : KeyedSubtree(
                                    key: ValueKey('cat_${currentCategory.name}'), 
                                    child: _buildCategoryContent(currentCategory)
                                  )),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: AppTheme.primaryAccent,
            onPressed: _showAddDialog,
            child: const Icon(Icons.add, color: Colors.black, size: 28),
          ),
        );
      },
    );
  }
}
