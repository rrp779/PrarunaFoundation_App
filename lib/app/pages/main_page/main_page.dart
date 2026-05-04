import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'package:prarunafoundation_new_app/app/providers/drawer_provider.dart';
import 'package:prarunafoundation_new_app/app/providers/page_provider.dart';
import 'package:prarunafoundation_new_app/app/services/guest_service/course_service.dart';
import 'package:prarunafoundation_new_app/app/services/user_service/cart_service.dart';
import 'package:prarunafoundation_new_app/app/services/user_service/rewards_service.dart';
import 'package:prarunafoundation_new_app/app/services/user_service/user_service.dart';
import 'package:prarunafoundation_new_app/app/widgets/main_widget/main_drawer.dart';
import 'package:prarunafoundation_new_app/app/widgets/main_widget/main_widget.dart';
import 'package:prarunafoundation_new_app/common/common.dart';
import 'package:prarunafoundation_new_app/common/data/app_data.dart';
import 'package:prarunafoundation_new_app/common/data/app_language.dart';
import 'package:prarunafoundation_new_app/common/database/app_database.dart';
import 'package:prarunafoundation_new_app/common/utils/app_text.dart';
import 'package:prarunafoundation_new_app/config/colors.dart';
import 'package:prarunafoundation_new_app/locator.dart';

import '../../../common/enums/page_name_enum.dart';
import '../../../common/utils/object_instance.dart';
import '../../../config/assets.dart';
import '../../providers/app_language_provider.dart';



class MainPage extends StatefulWidget {
  static const String pageName = '/main';
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {

  double bottomNavHeight = 65;
  
  @override
  void initState() {
    super.initState();

    FlutterNativeSplash.remove();
    locator<DrawerProvider>().isOpenDrawer = false;


    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      
      AppDataBase.getCoursesAndSaveInDB();
      
      addListener();

      FirebaseMessaging.instance.getToken().then((value) {
        try{
          UserService.sendFirebaseToken(value!);
        }catch(_){}
      });
    });

    getData();
  }


  getData(){

    CourseService.getReasons();

    AppData.getAccessToken().then((String value) {

      if(value.isNotEmpty){
        RewardsService.getRewards();
        CartService.getCart();
        UserService.getAllNotification();
      }
    });

  }

  @override
  void dispose() {
    // drawerController.dispose();
    super.dispose();
  }

  addListener(){
    drawerController.addListener(() { 
      if(locator<DrawerProvider>().isOpenDrawer != drawerController.value.visible){

        Future.delayed(const Duration(milliseconds: 300)).then((value) {          
          if(mounted){
            locator<DrawerProvider>().setDrawerState(drawerController.value.visible);
          }
        });
      }
      
    });
  }
  
  @override
  Widget build(BuildContext context) {
    bottomNavHeight = 65;
    

    if( !kIsWeb ){
      if(Platform.isIOS){

        SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [
          SystemUiOverlay.top
        ]);
      }
    }

    return PopScope(
      canPop: false,
      onPopInvoked: (v){
        if(locator<PageProvider>().page == PageNames.home){
          MainWidget.showExitDialog();
        }else{
          locator<PageProvider>().setPage(PageNames.home);
        }
      },
      child: Consumer<AppLanguageProvider>(
        builder: (context, languageProvider, _) {
          
          drawerController = AdvancedDrawerController();
          if(locator<DrawerProvider>().isOpenDrawer){
            drawerController.showDrawer();
          }else{
            drawerController.hideDrawer();
          }
          
          addListener();
      
          return directionality(
            child: Scaffold(
              resizeToAvoidBottomInset: false,
              backgroundColor: green77(),
              body: AdvancedDrawer(
                key: UniqueKey(),
                backdropColor: Colors.transparent,
      
                drawer: const MainDrawer(),
                
                openRatio: .6,
                openScale: .75,
                
                animationDuration: const Duration(milliseconds: 150),
                
                animateChildDecoration: false,
                animationCurve: Curves.linear,
      
                controller: drawerController,
                
                childDecoration: BoxDecoration(                 
                  color: Colors.transparent,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.12),
                      blurRadius: 30,
                      offset: const Offset(0, 10)
                    )
                  ]
                ),
      
                rtlOpening: locator<AppLanguage>().isRtl(),
                
                // background
                backdrop: Container(
                  width: getSize().width,
                  height: getSize().height,
                  color: green63,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      space(20),

                      Image.asset(AppAssets.worldPng,width: getSize().width * .8, fit: BoxFit.cover,),
                    ],
                  ),
                ),
      
                child: Consumer<PageProvider>(
                  builder: (context, pageProvider, _) {
                    return SafeArea(
                      bottom: false,
                      top: false,
                      child: Scaffold(
                        backgroundColor: green77(),
                        resizeToAvoidBottomInset: false,
                        // Bottom bar overlap fix: body must not extend behind bottomNavigationBar.
                        extendBody: false,
      
                        body: Column(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(42),
                                  bottomRight: Radius.circular(42),
                                ),
                                child: pageProvider.pages[pageProvider.page] ?? const SizedBox(),
                              ),
                            ),
                            Container(
                              height: 0,
                              color: green77(),
                            ),
                          ],
                        ),
                    
      
                        bottomNavigationBar: SizedBox(
                          height: 70 + MediaQuery.of(context).padding.bottom, // bottomNavHeight(65) + 5 for home button
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  top: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: double.infinity,
                                    height: double.infinity,
                                    color: green77(),
                                  ),
                                ),
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  top: 0,
                                  bottom: 0,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      MainWidget.navItem(PageNames.categories, pageProvider.page, appText.categories, AppAssets.categorySvg, (){
                                        pageProvider.setPage(PageNames.categories);
                                      }),
                                      MainWidget.navItem(PageNames.providers, pageProvider.page, appText.providers, AppAssets.provideresSvg, (){
                                        pageProvider.setPage(PageNames.providers);
                                      }),
                                      Transform.translate(
                                        offset: const Offset(0, -26),
                                        child: MainWidget.homeNavItem(PageNames.home, pageProvider.page, (){
                                          pageProvider.setPage(PageNames.home);
                                        }),
                                      ),
                                      MainWidget.navItem(PageNames.blog, pageProvider.page, appText.blog, AppAssets.blogSvg, (){
                                        pageProvider.setPage(PageNames.blog);
                                      }),
                                      MainWidget.navItem(PageNames.myClasses, pageProvider.page, appText.myClassess, AppAssets.classesSvg, (){
                                        pageProvider.setPage(PageNames.myClasses);
                                      }),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    
                      ),
                    );
                  }
                )
              ),
            )
          );
        }
      ),
    );
  }
}
