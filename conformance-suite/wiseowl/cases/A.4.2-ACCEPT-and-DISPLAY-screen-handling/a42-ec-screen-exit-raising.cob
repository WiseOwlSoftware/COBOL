      *>--- conformance-case
      *> id: a42-ec-screen-exit-raising
      *> rules: [DOC-A.4.2-10]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 Annex A.4.2: screen handling is not claimed, so
      *> an EC-SCREEN name in EXIT PROGRAM RAISING is refused (COBOL1707).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42XIT.
       PROCEDURE DIVISION.
       P0.
           EXIT PROGRAM RAISING EXCEPTION EC-SCREEN-LINE-NUMBER.
