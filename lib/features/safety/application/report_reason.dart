/// Why a person or message is reported (backend TRD 7.9). Shown in this
/// order on the report page.
enum ReportReason {
  harassment('harassment'),
  spam('spam'),
  sexual('sexual'),
  selfHarm('self_harm'),
  minorSafety('minor_safety'),
  other('other');

  new(this.wire);

  /// The value `POST /reports` takes.
  final String wire;
}
