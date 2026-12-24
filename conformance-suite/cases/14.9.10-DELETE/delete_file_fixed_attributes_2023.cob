      *>--- conformance-case
      *> id: delete_file_fixed_attributes_2023
      *> rules: [GR-14.9.10.4-18, GR-14.9.10.4-20]
      *> accept: {from: 2023}
      *> requires: [A.3-31]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.10.4 GR18: "If the attributes do not match the
      *> DELETE FILE statement is unsuccessful, and the I-O status
      *> value in the file connector referenced by file-name-1 is set
      *> to '39'. If the OVERRIDE phrase is specified, the file
      *> attributes are not checked." GR20: the file of a successful
      *> statement is deleted, with status 00.
      *> Which fixed file attributes are validated is the implementor's
      *> (GR19), so MISMATCH, whose organization and record size are
      *> not those of the file, is unsuccessful with 39 and the file is
      *> there, or successful with 00 and it is gone. The access mode
      *> is no fixed file attribute (§2023:9.1.6), so MODE is
      *> successful, and OVERRIDE is always.
      *> Fails if a status is another one, or if the file is there
      *> after 00 or gone after 39.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELFIXATT23.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F ASSIGN TO "DELFIX23.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
           SELECT M ASSIGN TO "DELFIX23.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K
               FILE STATUS IS ST.
           SELECT X ASSIGN TO "DELFIX23.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(20).
       FD  M.
       01  M-REC PIC X(20).
       FD  X.
       01  X-REC PIC X(40).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       01  D-ST PIC XX.
       01  L-ST PIC XX.
       01  K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM MAKE-FILE.
           DELETE FILE X
               ON EXCEPTION MOVE ST TO D-ST
               NOT ON EXCEPTION MOVE ST TO D-ST
           END-DELETE.
           PERFORM LOOK.
           IF (D-ST = "39" AND L-ST = "00")
                   OR (D-ST = "00" AND L-ST = "05")
               DISPLAY "MISMATCH AS THE RULES"
           ELSE
               DISPLAY "MISMATCH " D-ST " THEN OPEN " L-ST
           END-IF.
           PERFORM MAKE-FILE.
           DELETE FILE M
               ON EXCEPTION MOVE ST TO D-ST
               NOT ON EXCEPTION MOVE ST TO D-ST
           END-DELETE.
           PERFORM LOOK.
           DISPLAY "MODE " D-ST " THEN OPEN " L-ST.
           PERFORM MAKE-FILE.
           DELETE FILE OVERRIDE X
               ON EXCEPTION MOVE ST TO D-ST
               NOT ON EXCEPTION MOVE ST TO D-ST
           END-DELETE.
           PERFORM LOOK.
           DISPLAY "OVERRIDE " D-ST " THEN OPEN " L-ST.
           STOP RUN.
       MAKE-FILE.
           OPEN OUTPUT F.
           MOVE "A RECORD" TO F-REC.
           WRITE F-REC.
           CLOSE F.
       LOOK.
           OPEN INPUT F.
           MOVE ST TO L-ST.
           CLOSE F.
