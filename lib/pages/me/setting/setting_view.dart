import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:flutter_demo/generated/i18n/app_localizations.dart';
import 'package:flutter_demo/global/state.dart';
import 'package:flutter_demo/theme/global.dart';
import 'package:flutter_demo/layout/custom_app_bar.dart';
import 'package:flutter_demo/widget/panel/panel.dart';
import 'package:flutter_demo/widget/panel/panel_item.dart';
import 'package:flutter_demo/widget/panel/form_switch.dart';

import 'setting_view_model.dart';

/* 
 * 设置页面
 */
class SettingView extends StatefulWidget {
  const SettingView({super.key});

  @override
  State<SettingView> createState() => _SettingViewState();
}

class _SettingViewState extends State<SettingView> {
  late final SettingViewModel viewModel;

  /* 
   * 初始化
   */
  @override
  void initState() {
    super.initState();
    viewModel = SettingViewModel();

    // 在下一帧初始化 viewModel
    WidgetsBinding.instance.addPostFrameCallback((_) {
      viewModel.init(context);
    });
  }

  /* 
   * 页面构建
   */
  @override
  Widget build(BuildContext context) {
    final globalState = Provider.of<GlobalState>(context, listen: false);
    final themeVars = getCurrentThemeVars(context);

    return ChangeNotifierProvider.value(
      value: viewModel,
      child: Consumer<SettingViewModel>(
        builder: (context, viewModel, child) {
          /* 
           * 页面
           */
          return Scaffold(
            appBar: CustomAppBar(
              title: Text(AppLocalizations.of(context)!.title_setting),
            ),
            body: SingleChildScrollView(
              child: Column(
                children: [
                  Panel(
                    children: [
                      /* 主题 */
                      PanelItem(
                        label: AppLocalizations.of(context)!.theme,
                        value: viewModel.getThemeModeText(context),
                        showArrow: true,
                        onTap: () {
                          viewModel.changeThemeMode(context);
                        },
                      ),
                      /* 语言 */
                      PanelItem(
                        label: AppLocalizations.of(context)!.language,
                        value: viewModel.localeText,
                        showArrow: true,
                        onTap: () {
                          viewModel.changeLocale(context);
                        },
                      ),
                      /* 声音 */
                      FormSwitch(
                        label: AppLocalizations.of(context)!.title_sound,
                        switchValue: viewModel.model.isSoundEnabled,
                        onChanged: (value) {
                          viewModel.toggleIsSoundEnabled(context);
                        },
                      ),
                    ],
                  ),

                  /* 
                  * 退出登录按钮
                  */
                  if (globalState.userInfo != null) ...[
                    Container(
                      margin: EdgeInsets.only(top: themeVars.panelMargin),
                      padding: EdgeInsets.symmetric(
                        horizontal: themeVars.panelMargin,
                      ),
                      width: double.infinity,
                      height: themeVars.buttonLargeHeight,
                      child: OutlinedButton(
                        onPressed: () {
                          viewModel.logout(context);
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: themeVars.dangerColor),
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.btn_logout,
                          style: TextStyle(
                            fontSize: themeVars.buttonLargeFontSize,
                            color: themeVars.dangerColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
