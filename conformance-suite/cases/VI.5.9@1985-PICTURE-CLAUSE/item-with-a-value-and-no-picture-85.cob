      *>--- conformance-case
      *> id: item-with-a-value-and-no-picture-85
      *> rules: [1985-SR-VI.5.3.3-3, 1985-SR-VI.5.9.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: item-with-a-value-and-no-picture-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.3 SR5: "The PICTURE clause must be specified for
      *> every elementary item except an index data item or the subject
      *> of the RENAMES clause." (§1985:VI.5.3.3 SR3 says it too.) The
      *> marked entry has a VALUE clause and no PICTURE clause. COBOL
      *> 2002 is the first edition that takes the size from the literal.
      *> Fails if the compiler takes the PICTURE from the literal at 85,
      *> or asks for one only in an entry that has no clause at all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006VN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X.
           STOP RUN.
