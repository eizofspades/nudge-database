import 'package:flutter/material.dart';
import 'theme_service.dart';
import 'main.dart'; // Import to access buildGlobalNotificationIcon and buildGlobalNotificationDrawer

class ThemePage extends StatefulWidget {
  const ThemePage({super.key});

  @override
  State<ThemePage> createState() => _ThemePageState();
}

class _ThemePageState extends State<ThemePage> {
  Color? _initialColor;

  @override
  void initState() {
    super.initState();
    _initialColor = ThemeService().primaryColor;
  }

  void _showStatusDialog(String title, String message, bool isError) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.check_circle_outline, 
                 color: isError ? Colors.red : Colors.green),
            const SizedBox(width: 10),
            Text(title, style: TextStyle(color: isError ? Colors.red : Colors.green, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showSaveConfirmation() {
    final currentColor = ThemeService().primaryColor;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Save Theme"),
        content: const Text("Would you like to save this theme to your account? It will stay this way every time you log in."),
        actions: [
          TextButton(
            onPressed: () {
              // Revert to initial color if they cancel
              if (_initialColor != null) {
                ThemeService().changeColor(_initialColor!);
              }
              Navigator.pop(context);
            },
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              // Show a mini loading state or just proceed
              Navigator.pop(context); // Close the confirmation dialog
              
              // Show a loading indicator dialog
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator()),
              );

              try {
                await ThemeService().saveThemeToAccount();
                if (mounted) {
                  Navigator.pop(context); // Close loading indicator
                  setState(() => _initialColor = currentColor);
                  _showStatusDialog("Success", "Theme saved successfully!", false);
                }
              } catch (e) {
                if (mounted) {
                  Navigator.pop(context); // Close loading indicator
                  _showStatusDialog("Error", "Failed to save theme. Please try again.", true);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: currentColor == const Color(0xFFFFFFFF) ? const Color(0xFF1565C0) : currentColor,
              foregroundColor: Colors.white,
            ),
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, child) {
        final currentColor = ThemeService().primaryColor;

        final List<Color> themeColors = [
          const Color(0xFFFFFFFF), // White
          const Color(0xFF42A5F5), // Light Blue
          const Color(0xFF37474F), // Dark Grey
          const Color(0xFFC62828), // Red
          const Color(0xFF43A047), // Green
          const Color(0xFF00695C), // Teal
          const Color(0xFF1565C0), // Royal Blue
          const Color(0xFF26C6DA), // Cyan
        ];

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: currentColor == const Color(0xFFFFFFFF) ? Colors.blue : currentColor),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const StudentDashboard()),
                  (route) => false,
                );
              },
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 15.0),
                child: buildGlobalNotificationIcon(context),
              )
            ],
          ),
          endDrawer: buildGlobalNotificationDrawer(context),
          body: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: const NetworkImage('https://qsflnwpmcnhpungglzpm.supabase.co/storage/v1/object/public/assets/grid_pattern.png'),
                repeat: ImageRepeat.repeat,
                colorFilter: ColorFilter.mode(Colors.white.withOpacity(0.95), BlendMode.screen),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    "Customize Theme",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: currentColor == const Color(0xFFFFFFFF) ? const Color(0xFF1565C0) : currentColor,
                    ),
                  ),
                  Text(
                    "Personalize your experience!",
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                  const SizedBox(height: 30),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                        childAspectRatio: 1.4,
                      ),
                      itemCount: themeColors.length,
                      itemBuilder: (context, index) {
                        final color = themeColors[index];
                        final isSelected = currentColor.value == color.value;
                        final isWhiteCard = color == const Color(0xFFFFFFFF);

                        return GestureDetector(
                          onTap: () {
                            ThemeService().changeColor(color);
                            _showSaveConfirmation();
                          },
                          child: _buildThemeCard(color, isSelected, isWhiteCard),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildThemeCard(Color color, bool isSelected, bool isWhiteCard) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: isSelected
            ? Border.all(color: isWhiteCard ? Colors.blue : color, width: 3)
            : (isWhiteCard ? Border.all(color: Colors.grey.shade300) : null),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: 15,
            left: 10,
            right: 40,
            child: Container(
              height: 10,
              decoration: BoxDecoration(
                color: isWhiteCard ? Colors.blue : Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            right: 10,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: isWhiteCard ? Colors.blue : Colors.white.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
            ),
          ),
          if (isSelected)
            Center(
              child: Icon(
                Icons.check,
                color: isWhiteCard ? Colors.grey[300] : Colors.white.withOpacity(0.7),
                size: 60,
              ),
            ),
        ],
      ),
    );
  }
}
