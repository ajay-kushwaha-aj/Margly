import 'package:flutter/foundation.dart';

/// Sequenced KYC verification status matching Supabase & Admin `/admin/kyc`.
enum KycLifecycleStatus {
  pending,
  changesRequested,
  resubmitted,
  verified,
  rejected,
}

enum KycDocReviewState {
  pending,
  verified,
  reuploadRequired,
  rejected,
}

class KycDocumentRecord {
  final String docType;
  final String titleEn;
  final String titleHi;
  final KycDocReviewState state;
  final String? issueNote;
  final DateTime uploadedAt;

  const KycDocumentRecord({
    required this.docType,
    required this.titleEn,
    required this.titleHi,
    required this.state,
    this.issueNote,
    required this.uploadedAt,
  });

  KycDocumentRecord copyWith({
    KycDocReviewState? state,
    String? issueNote,
    bool clearIssueNote = false,
    DateTime? uploadedAt,
  }) {
    return KycDocumentRecord(
      docType: docType,
      titleEn: titleEn,
      titleHi: titleHi,
      state: state ?? this.state,
      issueNote: clearIssueNote ? null : (issueNote ?? this.issueNote),
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }
}

/// Shared reactive KYC state store powering both Driver & Partner apps.
/// Ensures newly registered users remain `pending` until Admin approves,
/// and surfaces exact per-document re-upload requests sent by KYC Officer.
class MarglyKycStore extends ChangeNotifier {
  final bool isPartner;
  KycLifecycleStatus _status;
  String? _officerNote;
  String _aadhaarMasked;
  List<KycDocumentRecord> _documents;

  MarglyKycStore({
    required this.isPartner,
    KycLifecycleStatus initialStatus = KycLifecycleStatus.pending,
    String? initialNote,
    String aadhaarMasked = 'XXXX-XXXX-4821',
    List<KycDocumentRecord>? initialDocuments,
  })  : _status = initialStatus,
        _officerNote = initialNote,
        _aadhaarMasked = aadhaarMasked,
        _documents = initialDocuments ?? _defaultDocs(isPartner);

  static List<KycDocumentRecord> _defaultDocs(bool isPartner) {
    final now = DateTime.now();
    if (isPartner) {
      return [
        KycDocumentRecord(
          docType: 'aadhaar_front',
          titleEn: 'Aadhaar Front (Masked)',
          titleHi: 'आधार फ्रंट (मास्क्ड)',
          state: KycDocReviewState.verified,
          uploadedAt: now,
        ),
        KycDocumentRecord(
          docType: 'aadhaar_back',
          titleEn: 'Aadhaar Back (Address)',
          titleHi: 'आधार बैक (पता)',
          state: KycDocReviewState.pending,
          uploadedAt: now,
        ),
        KycDocumentRecord(
          docType: 'live_selfie',
          titleEn: 'Live Selfie',
          titleHi: 'लाइव सेल्फ़ी',
          state: KycDocReviewState.pending,
          uploadedAt: now,
        ),
        KycDocumentRecord(
          docType: 'shop_proof',
          titleEn: 'PAN / Shop Proof',
          titleHi: 'PAN / दुकान प्रमाण',
          state: KycDocReviewState.pending,
          uploadedAt: now,
        ),
        KycDocumentRecord(
          docType: 'workshop_front',
          titleEn: 'Workshop Front Photo',
          titleHi: 'वर्कशॉप फ्रंट फ़ोटो',
          state: KycDocReviewState.pending,
          uploadedAt: now,
        ),
      ];
    }
    return [
      KycDocumentRecord(
        docType: 'dl_front',
        titleEn: 'Driving Licence (Front)',
        titleHi: 'ड्राइविंग लाइसेंस (फ्रंट)',
        state: KycDocReviewState.verified,
        uploadedAt: now,
      ),
      KycDocumentRecord(
        docType: 'live_selfie',
        titleEn: 'Live Selfie',
        titleHi: 'लाइव सेल्फ़ी',
        state: KycDocReviewState.pending,
        uploadedAt: now,
      ),
      KycDocumentRecord(
        docType: 'aadhaar_front',
        titleEn: 'Aadhaar Front (Masked)',
        titleHi: 'आधार फ्रंट (मास्क्ड)',
        state: KycDocReviewState.verified,
        uploadedAt: now,
      ),
      KycDocumentRecord(
        docType: 'aadhaar_back',
        titleEn: 'Aadhaar Back (Address)',
        titleHi: 'आधार बैक (पता)',
        state: KycDocReviewState.pending,
        uploadedAt: now,
      ),
    ];
  }

  /// Shared singleton stores (mirrors Driver / Partner ticket stores).
  static final MarglyKycStore driverShared = MarglyKycStore(
    isPartner: false,
    initialStatus: KycLifecycleStatus.pending,
  );

  static final MarglyKycStore partnerShared = MarglyKycStore(
    isPartner: true,
    initialStatus: KycLifecycleStatus.pending,
  );

  KycLifecycleStatus get status => _status;
  String? get officerNote => _officerNote;
  String get aadhaarMasked => _aadhaarMasked;
  List<KycDocumentRecord> get documents => List.unmodifiable(_documents);

  int get pendingReuploads => _documents
      .where((d) => d.state == KycDocReviewState.reuploadRequired)
      .length;

  /// Called when a user completes Sign Up — account ALWAYS stays `pending`
  /// until an Admin/KYC Officer approves.
  void markPendingAfterSignUp({String? aadhaarLast4}) {
    _status = KycLifecycleStatus.pending;
    _officerNote = null;
    if (aadhaarLast4 != null && aadhaarLast4.length == 4) {
      _aadhaarMasked = 'XXXX-XXXX-$aadhaarLast4';
    }
    _documents = _defaultDocs(isPartner);
    notifyListeners();
  }

  /// Simulates / applies an Admin KYC Officer re-upload request from `/admin/kyc`.
  void dispatchReuploadRequest({
    required List<String> docTypes,
    required String note,
  }) {
    _status = KycLifecycleStatus.changesRequested;
    _officerNote = note.trim();
    _documents = _documents.map((doc) {
      if (docTypes.contains(doc.docType)) {
        return doc.copyWith(
          state: KycDocReviewState.reuploadRequired,
          issueNote: note.trim(),
        );
      }
      return doc;
    }).toList();
    notifyListeners();
  }

  /// Called when the user taps "Re-upload" on a flagged document in the app.
  void reuploadDocument(String docType) {
    final now = DateTime.now();
    _documents = _documents.map((doc) {
      if (doc.docType == docType) {
        return doc.copyWith(
          state: KycDocReviewState.pending,
          clearIssueNote: true,
          uploadedAt: now,
        );
      }
      return doc;
    }).toList();
    notifyListeners();
  }

  /// Submits updated documents back to Admin KYC review queue.
  bool submitForReview() {
    if (pendingReuploads > 0) return false;
    _status = KycLifecycleStatus.resubmitted;
    _officerNote = null;
    notifyListeners();
    return true;
  }

  /// Applied when Admin approves from `/admin/kyc`.
  void markVerified() {
    _status = KycLifecycleStatus.verified;
    _officerNote = null;
    _documents = _documents
        .map((d) => d.copyWith(
              state: KycDocReviewState.verified,
              clearIssueNote: true,
            ))
        .toList();
    notifyListeners();
  }

  /// Applied when Admin rejects from `/admin/kyc`.
  void markRejected(String reason) {
    _status = KycLifecycleStatus.rejected;
    _officerNote = reason.trim();
    notifyListeners();
  }
}
