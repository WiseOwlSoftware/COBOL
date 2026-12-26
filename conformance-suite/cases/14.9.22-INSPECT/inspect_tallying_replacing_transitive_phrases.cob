      *>--- conformance-case
      *> id: inspect_tallying_replacing_transitive_phrases
      *> rules: [GR-14.9.22.4-16, 2014-GR-14.9.21.3-16,
      *>    2002-GR-14.8.21.3-15, 1985-GR-VI.6.18.4-14,
      *>    1985-GR-VI.6.18.4-15, 2002-GR-14.8.21.3-16, FMT-14.9.22.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.4 GR16 (§2014:14.9.21.3 GR16, §2002:14.8.21.3
      *> GR15): "The ALL, FIRST, and LEADING phrases are transitive
      *> across the operands that follow them until another ALL, FIRST,
      *> or LEADING phrase is encountered." §1985:VI.6.18.4 GR14: they
      *> "apply to each succeeding BY phrase until the next adjective
      *> appears." Here in the REPLACING phrase of the format with
      *> TALLYING and REPLACING.
      *> FIRST: ABAB has two A. The first A becomes X and, by the same
      *> phrase, the first B becomes Y.
      *> LEADING: AABA has three A. The two leading A become X, and the
      *> B, which is not at the first position, is no leading B.
      *> ENDED: in ABCABC the phrase FIRST holds for A and B, and ALL
      *> for the C after it.
      *> Fails if an operand with no phrase of its own is taken as ALL
      *> (XYAY, XXYA), or if FIRST holds for the last operand too
      *> (XYZABC).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M12INSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X4  PIC X(4) VALUE "ABAB".
       01  Y4  PIC X(4) VALUE "AABA".
       01  X6  PIC X(6) VALUE "ABCABC".
       01  N   PIC 9 VALUE 0.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT X4 TALLYING N FOR ALL "A"
               REPLACING FIRST "A" BY "X" "B" BY "Y".
           MOVE N TO N-E.
           DISPLAY "FIRST   " N-E " " X4.
           MOVE 0 TO N.
           INSPECT Y4 TALLYING N FOR ALL "A"
               REPLACING LEADING "A" BY "X" "B" BY "Y".
           MOVE N TO N-E.
           DISPLAY "LEADING " N-E " " Y4.
           MOVE 0 TO N.
           INSPECT X6 TALLYING N FOR ALL "B"
               REPLACING FIRST "A" BY "X" "B" BY "Y"
                         ALL "C" BY "Z".
           MOVE N TO N-E.
           DISPLAY "ENDED   " N-E " " X6.
           STOP RUN.
