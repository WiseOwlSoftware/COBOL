      *>--- conformance-case
      *> id: any_length_returning_item_of_a_method
      *> rules: [2002-GR-8.5.4-3, 2014-GR-8.5.4-3, GR-8.5.4-3,
      *>    2002-SR-13.16.2.2-2, SR-8.4.3.4.3-4, 2014-SR-8.4.2.4.2-4,
      *>    2002-SR-8.4.2.4.2-4, SR-13.18.2.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.5.4 (3), §2014:8.5.4 (3), §2023:8.5.4 (3): an ANY
      *> LENGTH item that corresponds to an argument or returning
      *> item that is a zero-length item is a zero-length item.
      *> The group G, passed BY CONTENT, has 3 occurrences, then 0,
      *> so the formal parameter AL has the length 3, then 0. AL is
      *> the returning item of an INVOKE, which COBOL 2002 permits
      *> (§2002:14.7.2.2 (4); a CALL does not take it there,
      *> §2002:14.8.4.2 SR10), and the returning item R of the
      *> method, also ANY LENGTH, has the length of AL.
      *> Fails if R has the length 1 of its PICTURE, or a length that
      *> does not follow AL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALINV1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ALINVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  G.
           05 E PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       P1.
           MOVE 3 TO N
           MOVE "ABC" TO G
           CALL "ALINV2" AS NESTED USING BY CONTENT G
           MOVE 0 TO N
           CALL "ALINV2" AS NESTED USING BY CONTENT G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALINV2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE ALINVC.
       01  W PIC Z9.
       LINKAGE SECTION.
       01  AL PIC X ANY LENGTH.
       PROCEDURE DIVISION USING AL.
       P2.
           MOVE FUNCTION LENGTH (AL) TO W
           DISPLAY "ARGUMENT  " W
           INVOKE ALINVC "NEW" RETURNING O
           INVOKE O "ALRET" RETURNING AL
           DISPLAY "AL [" AL "]"
           GOBACK.
       END PROGRAM ALINV2.
       END PROGRAM ALINV1.
       IDENTIFICATION DIVISION.
       CLASS-ID. ALINVC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ALRET.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  W PIC Z9.
       LINKAGE SECTION.
       01  R PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
       P3.
           MOVE FUNCTION LENGTH (R) TO W
           DISPLAY "RETURNING " W
           MOVE "XYZXYZ" TO R
           GOBACK.
       END METHOD ALRET.
       END OBJECT.
       END CLASS ALINVC.
