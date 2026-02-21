import 'package:taller/controllers/net_controller.dart';
import 'package:taller/models/providers/notificacion_provider.dart';
import 'package:taller/models/providers/usuario_provider.dart';
import 'package:taller/views/appointments_screen.dart';
import 'package:taller/views/chat_page.dart';
import 'package:taller/views/home_screen.dart';
import 'package:taller/views/profile_screen.dart';
import 'package:taller/views/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../moto_screen.dart';
import '../notifications_screen.dart';

class BottomNavBar extends StatefulWidget {
  final int initialIndex;
  const BottomNavBar({super.key, this.initialIndex = 0});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late int currentPage = 0;
  final netController = NetworkController();
  bool unseenNotifications = false;

  @override
  void initState() {
    super.initState();
    netController.checkInternetConnection(
      onInternetConnected: _onInternetConnected,
      onInternetDisconnected: _onInternetDisconnected,
    );
    _initTabController();
  }

  @override
  void dispose() {
    super.dispose();
    _tabController.dispose();
    netController.listener.cancel();
  }

  void _initTabController() async {
    _tabController = TabController(length: 4, vsync: this);
    _tabController.index = widget.initialIndex;
    _tabController.animation!.addListener(() {
      final value = _tabController.animation!.value.round();
      if (value != currentPage && mounted) {
        changePage(value);
      }
    });
    if (!await Permission.notification.isGranted) {
      await Permission.notification.request();
    }
    bool unseen = await getUnseenNotifications();
    setState(() {
      unseenNotifications = unseen;
    });
  }

  void _onInternetConnected() {
    setState(() {});
  }

  void _onInternetDisconnected() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SplashScreen(action: 'checkInternet'),
      ),
    );
  }

  void changePage(int newPage) {
    setState(() {
      currentPage = newPage;
    });
  }

  Widget _noConnectionMessage() {
    return Padding(
      padding: EdgeInsets.all(32),
      child: Center(
        child: Text(
          "Parece que no tienes conexión a internet. Verifica tu conexión y vuelve a intentarlo",
        ),
      ),
    );
  }

  Future<bool> getUnseenNotifications() async {
    return NotificationProvider.instance.unseenNotifications(
      UsuarioProvider.instance.usuarioActual.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: Padding(
          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 36),
          child: Text('Casabike'),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 30),
            child: IconButton(
              icon: Icon(
                unseenNotifications
                    ? Icons.notifications_active
                    : Icons.notifications,
              ),
              onPressed: () {
                setState(() {
                  unseenNotifications = false;
                });
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => NotificationsScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SafeArea(
              child: TabBarView(
                controller: _tabController,
                children: [
                  !netController.hasInternet
                      ? _noConnectionMessage()
                      : ChatPage(),
                  !netController.hasInternet
                      ? _noConnectionMessage()
                      : MotoScreen(),
                  !netController.hasInternet
                      ? _noConnectionMessage()
                      : AppointmentsScreen(),
                  !netController.hasInternet
                      ? _noConnectionMessage()
                      : ProfileScreen(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        margin: EdgeInsets.symmetric(horizontal: 36, vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.3),
              spreadRadius: 2,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: SizedBox(
          height: 70,
          child: TabBar(
            dividerColor: Colors.transparent,
            controller: _tabController,
            labelStyle: TextStyle(color: Theme.of(context).primaryColor),
            unselectedLabelColor: Colors.grey,
            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(35),
              color: Colors.transparent,
            ),
            tabs: [
              Tab(icon: Icon(Icons.chat_outlined, size: 28)),
              Tab(icon: Icon(Icons.motorcycle_rounded, size: 28)),
              Tab(icon: Icon(Icons.pending_actions_rounded, size: 28)),
              //Tab(icon: Icon(Icons.business_rounded, size: 28)),
              Tab(icon: Icon(Icons.person_outline_outlined, size: 28)),
            ],
          ),
        ),
      ),
    );
  }
}
