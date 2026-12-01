import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_demo/generated/i18n/app_localizations.dart';

import 'package:flutter_demo/widget/panel/panel.dart';
import 'package:flutter_demo/widget/panel/panel_item.dart';

import 'me_view_model.dart';

/* 
 * 个人中心
 */
class MeView extends StatefulWidget {
  const MeView({super.key});

  @override
  State<MeView> createState() => _MeViewState();
}

class _MeViewState extends State<MeView> {
  late final MeViewModel viewModel;

  /* 
   * 初始化
   */
  @override
  void initState() {
    super.initState();
    viewModel = MeViewModel();
  }

  /* 
   * 页面构建
   */
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: viewModel,
      child: Consumer<MeViewModel>(
        builder: (context, viewModel, child) {
          /* 
           * 页面
           */
          return Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Panel(
                      children: [
                        // 设置
                        PanelItem(
                          label: AppLocalizations.of(context)!.title_setting,
                          showArrow: true,
                          onTap: () {
                            GoRouter.of(context).pushNamed('me/setting');
                          },
                        ),

                        // 关于
                        PanelItem(
                          label: AppLocalizations.of(context)!.title_about,
                          showArrow: true,
                          onTap: () {
                            GoRouter.of(context).pushNamed('me/about');
                          },
                        ),

                        // 联系我们
                        PanelItem(
                          label: AppLocalizations.of(context)!.title_contact_us, // 联系我们
                          showArrow: true,
                          onTap: () {
                            GoRouter.of(context).pushNamed('me/contact');
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
