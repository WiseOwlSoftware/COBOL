      *>--- conformance-case
      *> id: 1985-SR-IV_4_3_8_1-3-section-of-other-program
      *> rules: [1985-SR-IV.4.3.8.1-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-IV_4_3_8_1-3-section-of-other-program-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.1 SR3: "A paragraph-name or section-name
      *> appearing in a program may not be referenced from any other
      *> program". PX is a section of the containing program, and the
      *> PERFORM of the contained program names it; no name PX is in the
      *> contained program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CSOP.
       PROCEDURE DIVISION.
       PO SECTION.
       PO-1.
           CALL "R7CSOPI".
           STOP RUN.
       PX SECTION.
       PX-1.
           DISPLAY "PX".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CSOPI.
       PROCEDURE DIVISION.
       PI SECTION.
       PI-1.
<<         PERFORM PX.
           EXIT PROGRAM.
       END PROGRAM R7CSOPI.
       END PROGRAM R7CSOP.
