      *>--- conformance-case
      *> id: a42-ec-screen-goback-raising
      *> rules: [DOC-A.4.2-10]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 Annex A.4.2: screen handling is not claimed, so
      *> an EC-SCREEN name in GOBACK RAISING is refused (COBOL1707).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42GOB.
       PROCEDURE DIVISION.
       P0.
           GOBACK RAISING EXCEPTION EC-SCREEN-LINE-NUMBER.
