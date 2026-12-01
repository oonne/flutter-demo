import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:flutter_demo/layout/custom_app_bar.dart';

import 'user_info_view_model.dart';

/* 
 * 用户信息页面
 */
class UserInfoView extends StatefulWidget {
  const UserInfoView({super.key});

  @override
  State<UserInfoView> createState() => _UserInfoViewState();
}

class _UserInfoViewState extends State<UserInfoView> {
  late final UserInfoViewModel viewModel;

  /* 
   * 初始化
   */
  @override
  void initState() {
    super.initState();
    viewModel = UserInfoViewModel();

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
    return ChangeNotifierProvider.value(
      value: viewModel,
      child: Consumer<UserInfoViewModel>(
        builder: (context, viewModel, child) {
          /* 
           * 页面
           */
          return Scaffold(
            appBar: CustomAppBar(title: const Text('用户信息')),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('token: ${viewModel.model.token}'),
                  const SizedBox(height: 10),
                  Text('refreshToken: ${viewModel.model.refreshToken}'),
                  const SizedBox(height: 10),
                  Text('refreshTime: ${viewModel.tokenRefreshTime}'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
