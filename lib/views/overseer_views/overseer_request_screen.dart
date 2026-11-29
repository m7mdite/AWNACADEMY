import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/overseer_controllers/overseer_requests_controller.dart';
import '../../models/requests_models/treatment_request_model.dart';
import '../../utils/app_constants/colors_constant.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/default_no_data.dart';
import '../widgets/requests/card_request_processing.dart';

/// طلبات المشرف: قيد المعالجة | المكتملة | المرفوضة.
class OverseerRequestScreen extends StatelessWidget {
  final OverseerRequestsControllerImpl controller =
      Get.put(OverseerRequestsControllerImpl());
  OverseerRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: CustomAppBar(title: "الطلبات", automaticallyImplyLeading: false),
        body: GetBuilder<OverseerRequestsControllerImpl>(
          builder: (c) {
            return Column(
              children: [
                TabBar(
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.primary,
                  tabs: [
                    Tab(text: 'قيد المعالجة (${c.requestList.length})'),
                    Tab(text: 'المكتملة (${c.finishedList.length})'),
                    Tab(text: 'المرفوضة (${c.rejectedList.length})'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _list(
                        items: c.requestList,
                        loading: c.loadingProcessing,
                        onRefresh: () async => c.getProcessingRequest(),
                        onTap: c.showRequest,
                      ),
                      _list(
                        items: c.finishedList,
                        loading: c.loadingFinished,
                        onRefresh: c.getFinishedRequests,
                        onTap: c.showArchivedRequest,
                      ),
                      _list(
                        items: c.rejectedList,
                        loading: c.loadingRejected,
                        onRefresh: c.getRejectedRequests,
                        onTap: c.showArchivedRequest,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _list({
    required List<TreatmentRequestModel> items,
    required bool loading,
    required Future<void> Function() onRefresh,
    required void Function(TreatmentRequestModel) onTap,
  }) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: loading && items.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                Center(child: CircularProgressIndicator()),
              ],
            )
          : items.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [DefaultNoData()],
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: items.length + 1,
                  itemBuilder: (context, index) {
                    if (index == items.length) return const SizedBox(height: 100);
                    return CardRequestProcessing(
                      requestModel: items[index],
                      onTap: () => onTap(items[index]),
                    );
                  },
                ),
    );
  }
}
