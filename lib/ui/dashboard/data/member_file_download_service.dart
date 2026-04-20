import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/member_meeting.dart';
import '../models/user_transaction.dart';

class MemberFileDownloadService {
  MemberFileDownloadService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<String> downloadReceipt(UserTransaction transaction) async {
    final String? path = transaction.receiptDownloadUrl;
    if (path == null || path.trim().isEmpty) {
      throw ApiException('Aucun recu disponible pour cette transaction.');
    }

    final String receiptReference =
        transaction.receiptNumber?.trim().isNotEmpty == true
        ? transaction.receiptNumber!.trim()
        : 'transaction-${transaction.id}';

    return _apiClient.downloadFile(
      path,
      fileName: 'recu-$receiptReference.pdf',
      subdirectory: 'receipts',
    );
  }

  Future<String> downloadCertificate({required int year}) async {
    return _apiClient.downloadFile(
      '/api/v1/member/certificate',
      fileName: 'certificat-adhesion-$year.pdf',
      subdirectory: 'certificates',
    );
  }

  Future<String> downloadMeetingAttachment(
    MeetingAttachment attachment, {
    required int meetingId,
  }) async {
    final String? path = attachment.downloadUrl;
    if (!attachment.downloadAvailable || path == null || path.trim().isEmpty) {
      throw ApiException('Le document de reunion est indisponible.');
    }

    final String fileName = attachment.fileName.trim().isNotEmpty
        ? attachment.fileName.trim()
        : 'reunion-$meetingId-document-${attachment.id}';

    return _apiClient.downloadFile(
      path,
      fileName: fileName,
      subdirectory: 'meeting-documents',
    );
  }
}
