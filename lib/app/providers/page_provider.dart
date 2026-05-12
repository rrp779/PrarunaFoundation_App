import 'package:flutter/material.dart';
import 'package:prarunafoundation_new_app/app/pages/main_page/categories_page/categories_page.dart';
import 'package:prarunafoundation_new_app/app/pages/main_page/home_page/home_page.dart';
import 'package:prarunafoundation_new_app/common/enums/page_name_enum.dart';

import '../pages/main_page/store_page/store_page.dart';
import '../pages/main_page/classes_page/classes_page.dart';
import '../pages/main_page/providers_page/providers_page.dart';

class PageProvider extends ChangeNotifier{

  PageNames page = PageNames.home;

  Map<PageNames,Widget> pages = {
    PageNames.home : const HomePage(),
    PageNames.categories : const CategoriesPage(),
    PageNames.providers : const ProvidersPage(),
    PageNames.store : const StorePage(),
    PageNames.myClasses : const ClassesPage(),
  };

  setPage(PageNames data,{bool emit=true}){

    page = data;
    if(emit){
      notifyListeners();
    }
  }
}