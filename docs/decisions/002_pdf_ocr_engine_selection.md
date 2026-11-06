# Decision Record: PDF Extraction & OCR Engine Selection

## Context
Folio requires a local, offline-first pipeline to extract structured text and layout geometry from PDF files. It needs to detect pages with unusable text (e.g., scanned images or garbled encodings) and perform OCR on those specific pages. The primary target languages include English and Tamil.

## Alternatives Considered

### PDF Native Text Extraction & Rendering
1. **Syncfusion Flutter PDF**: Robust, but uses a commercial/community licensing model which could restrict distribution or enterprise use.
2. **pdfrx (with pdfrx_engine)**: Built on top of PDFium. Uses an MIT/BSD-style license. Provides raw text extraction (`PdfPageText` with text fragments and character rects), page layout dimensions, and allows rendering pages into raw RGBA pixels (useful for passing to OCR).
3. **pdf_text / pdfx**: Older or less robust support for precise fragment bounding boxes and rendering combos.

### OCR Engine
1. **Tesseract (locally compiled)**: Very large bundled size, difficult to manage cross-platform building via Dart FFI without excessive maintenance.
2. **Google ML Kit Text Recognition (`google_mlkit_text_recognition`)**: 
   - Provides native, on-device OCR.
   - Requires no cloud uploads.
   - Includes distinct language models (e.g., `TextRecognitionScript.tamil`) that download via Google Play Services on Android or are bundled on iOS.
   - High speed and accuracy with good bounding box geometry.

## Decision
**Selected PDF Parser**: `pdfrx` (and its underlying `pdfrx_engine` / PDFium wrapper). It provides exact bounding boxes for native text fragments and handles rendering for OCR fallback.

**Selected OCR Engine**: `google_mlkit_text_recognition`. We will use it configured with script selectors for Latin and Tamil. It satisfies the strict offline and no-cloud requirements.

## Limitations
1. **Tamil ML Kit Support**: While the `TextRecognitionScript.tamil` API exists, Android devices without Play Services might not be able to download the model dynamically, which will degrade to failure or English fallback. iOS bundles it, which increases app size.
2. **pdfrx Web Support**: PDFium compilation for Web uses WebAssembly, which works but might have varying memory limits depending on the browser.
3. **Layout Fidelity**: Multicolumn detection is heuristic. We will combine fragments horizontally and vertically based on coordinates, but precise table structures might be approximated as standard paragraphs.

## Conclusion
This pipeline will use `pdfrx` for the first pass (Native Extraction) and `google_mlkit_text_recognition` on pages flagged as having insufficient or garbled native text (Fallback OCR).
