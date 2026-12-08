import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

const hollyPrimary = Color(0xFF285A47);
const hollyBackground = Color(0xFFFCFDFB);

void goHome(BuildContext context) =>
    Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
void goBack(BuildContext context) {
  if (Navigator.canPop(context)) {
    Navigator.pop(context);
  } else {
    goHome(context);
  }
}

class SecondaryAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SecondaryAppBar({super.key, required this.title});
  final String title;
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  @override
  Widget build(BuildContext context) => AppBar(
    title: Text(title),
    backgroundColor: hollyBackground,
    leading: IconButton(
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back),
      onPressed: () => goBack(context),
    ),
    actions: [
      TextButton(onPressed: () => goHome(context), child: const Text('Home')),
    ],
  );
}

class MainNavigationBar extends StatelessWidget {
  const MainNavigationBar({super.key, required this.selectedIndex});
  final int selectedIndex;
  @override
  Widget build(BuildContext context) {
    const labels = ['Home', 'Sales', 'Stock', 'More'];
    const routes = ['/home', '/sales', '/inventory', '/more'];
    const icons = ['home', 'sales', 'stock'];
    return BottomNavigationBar(
      currentIndex: selectedIndex,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: hollyPrimary,
      onTap: (index) {
        if (index != selectedIndex) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            routes[index],
            (_) => false,
          );
        }
      },
      items: List.generate(
        4,
        (index) => BottomNavigationBarItem(
          label: labels[index],
          icon: index == 3
              ? const Icon(Icons.more_horiz)
              : SvgPicture.asset(
                  'assets/icons/${icons[index]}.svg',
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(
                    index == selectedIndex ? hollyPrimary : Colors.grey,
                    BlendMode.srcIn,
                  ),
                ),
        ),
      ),
    );
  }
}
