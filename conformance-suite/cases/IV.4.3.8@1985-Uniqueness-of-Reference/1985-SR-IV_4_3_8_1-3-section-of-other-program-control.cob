      *>--- conformance-case
      *> id: 1985-SR-IV_4_3_8_1-3-section-of-other-program-control
      *> rules: [1985-SR-IV.4.3.8.1-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_3_8_1-3-section-of-other-program:
      *> the PERFORM names a section of the contained program itself.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CSOPK.
       PROCEDURE DIVISION.
       PO SECTION.
       PO-1.
           CALL "R7CSOKI".
           STOP RUN.
       PX SECTION.
       PX-1.
           DISPLAY "PX".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CSOKI.
       PROCEDURE DIVISION.
       PI SECTION.
       PI-1.
           PERFORM PY.
           EXIT PROGRAM.
       PY SECTION.
       PY-1.
           DISPLAY "PY".
       END PROGRAM R7CSOKI.
       END PROGRAM R7CSOPK.
