      *>--- conformance-case
      *> id: validate_status_table_of_the_maximum
      *> rules: [SR-13.18.62.3-7, 2002-SR-13.16.60.2-6,
      *>    2014-SR-13.18.62.2-7, 2002-GR-13.16.60.3-7,
      *>    2014-GR-13.18.62.3-7, GR-13.18.62.4-7]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR7b: the subject and identifier-2 are subject
      *> to OCCURS clauses of the same number of occurrences; if that
      *> of identifier-2 has a DEPENDING phrase, "the maximum integer
      *> of the TO phrase is used in determining the number of
      *> occurrences of identifier-2". IN-X occurs 1 to 3 times and the
      *> status table 3 times: legal, and the statuses are matched one
      *> by one. IN-X (2) is a letter in a numeric item, so its format
      *> is in error and the others are not.
      *> §2014:13.18.62.2 SR7 and §2002:13.16.60.2 SR6 are the same.
      *> Fails if the entry is refused, or if a status goes to another
      *> occurrence.
      *> With CNT 2 the third occurrence is not processed, so it is
      *> "neither valid nor invalid" to the clause, whose data item is
      *> initialized (§2002:13.16.60.3 GR7): the N left there by the
      *> first VALIDATE is a space. A compiler that judges every
      *> occurrence up to the maximum prints E or N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTDEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 3.
       01  IN-REC.
           05  IN-X PIC 9 OCCURS 1 TO 3 TIMES DEPENDING ON CNT.
       01  ERR-TAB.
           05  ERR-T PIC X OCCURS 3 TIMES
               VALIDATE-STATUS IS "E" WHEN ERROR
               ON FORMAT FOR IN-X
               VALIDATE-STATUS IS "N" WHEN NO ERROR
               ON FORMAT FOR IN-X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "1A3" TO IN-REC.
           VALIDATE IN-REC.
           DISPLAY "[" ERR-TAB "]".
           MOVE 2 TO CNT.
           MOVE "1A" TO IN-REC.
           VALIDATE IN-REC.
           DISPLAY "[" ERR-TAB "]".
           STOP RUN.
