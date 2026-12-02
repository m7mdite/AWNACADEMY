import '../../../api_link.dart';
import '../crud.dart';

class RequestRemote {
  final Crud crud;
  RequestRemote(this.crud);

  // ========== GET ==========
  Future<ApiResult> getTreatments() => crud.getData(ApiLink.treatments);

  Future<ApiResult> getTreatmentRequestsForOverseer() =>
      crud.getData(ApiLink.treatmentRequestsForOverseer);

  Future<ApiResult> getCompletedRequest() =>
      crud.getData(ApiLink.getCompletedRequests);

  Future<ApiResult> getRejectedPatientRequest() =>
      crud.getData(ApiLink.getRejectedRequests);

  Future<ApiResult> changeCaseRequestData(Map data, String idR, String idC) =>
      crud.putData('${ApiLink.changeCaseRequest}/$idR', data, id: idC);

  Future<ApiResult> rejectRequestData(Map data, String id) =>
      crud.putData(ApiLink.rejectRequest, data, id: id);

  Future<ApiResult> complateRequestData(Map data, String id) =>
      crud.putData(ApiLink.complateRequest, data, id: id);

  Future<ApiResult> addEvaluationRequestData(Map data, String id) =>
      crud.putData(ApiLink.addEvaluationRequest, data, id: id);

}
