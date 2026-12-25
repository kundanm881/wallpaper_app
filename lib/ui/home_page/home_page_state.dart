import 'package:flutter/material.dart';

import 'controller/home_page.controller.dart';
import 'home_page.dart';

abstract class HomePageState extends State<HomePage> {
  final pageScaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController searchController = TextEditingController();
  final ScrollController pageScrollController = ScrollController();

  late HomePageController homePageController;

  @override
  void initState() {
    super.initState();
    homePageController = HomePageController()..loadImage();
    pageScrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!pageScrollController.hasClients) return;
    final position = pageScrollController.position;
    if (position.pixels >= position.maxScrollExtent - 320) {
      homePageController.loadMore();
    }
  }

  @override
  void dispose() {
    pageScrollController.removeListener(_onScroll);
    pageScrollController.dispose();
    searchController.dispose();
    super.dispose();
  }
}
