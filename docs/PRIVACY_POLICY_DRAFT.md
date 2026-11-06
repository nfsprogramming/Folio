# Folio Privacy Policy (Draft)

**Last Updated:** [Insert Date Before Publishing]

## Introduction
This Privacy Policy explains how Folio ("we," "our," or "the App") handles your data. Folio is designed as a local-first PDF reader. Our guiding principle is to prioritize on-device processing where possible, ensuring your documents remain under your control.

## Data Collection and Transmission
Based on an audit of the application's source code, **Folio does not include custom code to collect, transmit, or share personal information, usage analytics, or document data.**

However, please be aware that the compiled application does request the Android `INTERNET` and `ACCESS_NETWORK_STATE` permissions. These permissions are automatically merged into the final application by third-party dependencies (such as Google ML Kit and Google Play Services) and are not explicitly requested by Folio's core application code. The exact network activity of these third-party dependencies is unverified by our audits; they may communicate independently of Folio's application code.

## Local Processing
The core document processing workflows within Folio are designed to operate locally:
- **PDF Storage:** Imported PDFs are copied into Folio's sandboxed local application directory on your device.
- **Text Extraction:** Native text extraction from PDFs is performed entirely locally without network access.
- **Derived Data:** Reading progress, favorites, and extraction results are stored locally in an on-device SQLite database.

## Third-Party Services (Google ML Kit OCR)
Folio uses Google ML Kit to provide Optical Character Recognition (OCR) fallback for documents where native text extraction fails. 
- The OCR inference executes locally on your device. 
- However, Google Play Services requires network access to silently download necessary language models upon first use. This behavior is managed at the OS level by Google Play Services and requires the `INTERNET` permission.
- Currently, Folio's OCR integration is configured exclusively for Latin script recognition. While native text extraction may preserve characters in other scripts (e.g., Tamil Unicode), the OCR fallback explicitly does not support them and will not attempt to recognize them.

## Document Deletion (Feature Status)
Currently, a UI for deleting imported documents has not been implemented. Once implemented, removing a document will be designed to delete the local PDF copy and its associated metadata from the internal database.

## Contact
If you have questions about this privacy policy or Folio's privacy practices, please contact: [Insert Contact Email / Repository URL]
