      *>--- conformance-case
      *> id: same_as_object_reference_outside_the_file_section
      *> rules: [SR-13.18.49.3-6, 2014-SR-13.18.49.2-6,
      *>    2002-SR-13.16.47.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR6 (§2014:13.18.49.2 SR6 and
      *> §2002:13.16.47.2 SR6 the same): "When the SAME AS clause is
      *> specified in the file section, the description of
      *> data-name-1, including its subordinate data items, shall not
      *> contain a data item described with a USAGE OBJECT REFERENCE
      *> clause."
      *> Here the clause is in the working-storage section, so P may
      *> take the description of O, an object reference. P is one too:
      *> it can be set to null and to O, and O to P.
      *> Fails if the clause is refused for an object reference in
      *> every section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE.
       01  P SAME AS O.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO NULL
           SET O TO P
           IF O = NULL DISPLAY "O NULL" ELSE DISPLAY "O OTHER" END-IF
           IF P = O DISPLAY "SAME" ELSE DISPLAY "OTHER" END-IF
           STOP RUN.
