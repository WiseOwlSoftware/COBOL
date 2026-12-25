*>--- conformance-case
*> id: pb1083-contained-program-intrinsic-name
*> rules: [SR-12.3.8.3-12, 2014-GR-12.3.3-1, 2014-SR-12.3.7.2-12,
*>    2002-SR-12.2.7.2-12]
*> flag: {kind: syntax, at: {from: 2002}, why: "The REPOSITORY paragraph and the PROGRAM-ID paragraph show it"}
*> control: pb1083-contained-program-intrinsic-name-control
*> source-format: free
*>---
      *> ISO/IEC 1989:2023 §2023:12.3.8.3 SR12 with §2023:12.3.4 GR1 (kb/Work PB1083):
      *> the program-name MOD of a CONTAINED program is a user-defined word
      *> declared within the scope of its container's REPOSITORY paragraph,
      *> which identifies the intrinsic-function-name MOD (FUNCTION MOD
      *> INTRINSIC). Fails if a compiler looks only at the words of the
      *> program that has the paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1083CP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION MOD INTRINSIC.
       PROCEDURE DIVISION.
           CALL "MOD"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOD. *> <<
       PROCEDURE DIVISION.
           DISPLAY "INNER"
           GOBACK.
       END PROGRAM MOD.
       END PROGRAM PB1083CP.
