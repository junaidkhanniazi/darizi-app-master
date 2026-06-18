/// Central source of truth for company/app branding shown in invoice PDFs
/// and other customer-facing documents.
///
/// Mirrors the information already present in [AboutScreen] so that any
/// future update to company details only needs to happen in one place.
/// If the owner has not configured their own shop info, the fallback copies
/// below are used.
class AppBranding {
  AppBranding._();

  /// Developer / maker company name shown in the PDF footer.
  static const String companyName = 'GOFTECH Solutions';

  /// Public website — printed in the footer.
  static const String website = 'www.goftechsolutions.com';

  /// Support e-mail — printed in the footer.
  static const String email = 'info@goftechsolutions.com';

  /// Tagline shown below the company name.
  static const String tagline = 'Powered by Assan Tailor';

  /// Full one-line footer string used in the PDF.
  /// Format: "<tagline> · <website>"
  static String get pdfFooterLine => '$tagline  ·  $website';

  /// Two-line footer for richer PDF layouts.
  static String get pdfFooterLineCompact => '$tagline';
}
