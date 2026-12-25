      *>--- conformance-case
      *> id: national_key_defaults_to_the_native_sequence
      *> rules: [2002-GR-12.3.4.6.3-5, 2002-GR-12.2.6.3-7]
      *> accept: [2002]
      *> requires: [A.3-41]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.6.3 GR5: with no alphabet-name-2, "the native
      *> national collating sequence applies to any record keys of
      *> class national". What that order is, the implementor says;
      *> but it is the order of an alphabet defined FOR NATIONAL IS
      *> NATIVE. The files F and G hold the same five records and
      *> differ in one clause: G names that alphabet FOR NATIONAL,
      *> F names an alphanumeric alphabet alone, Z before Y down to
      *> a, which does not reach a national key. Read in ascending
      *> key order, the two give the same records.
      *> Fails if a national key without a clause is ordered by the
      *> file's alphanumeric alphabet or in any order but the
      *> native one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "ZYX9876543210MCBAcba"
           ALPHABET NAT FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "NATKEYF.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK
               COLLATING SEQUENCE FOR ALPHANUMERIC IS REV.
           SELECT G ASSIGN TO "NATKEYG.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS GK
               COLLATING SEQUENCE FOR NATIONAL IS NAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05  FK PIC N.
       FD  G.
       01  GR.
           05  GK PIC N.
       WORKING-STORAGE SECTION.
       01  TK GROUP-USAGE NATIONAL VALUE N"MAZcb".
           05  TK-N PIC N OCCURS 5.
       01  I PIC 9.
       01  I-X PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F G
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               MOVE TK-N(I) TO FK GK
               WRITE FR INVALID KEY DISPLAY "F INVALID KEY"
               END-WRITE
               WRITE GR INVALID KEY DISPLAY "G INVALID KEY"
               END-WRITE
           END-PERFORM
           CLOSE F G
           OPEN INPUT F G
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               READ F NEXT RECORD AT END DISPLAY "F AT END"
               END-READ
               READ G NEXT RECORD AT END DISPLAY "G AT END"
               END-READ
               MOVE I TO I-X
               IF FK = GK
                   DISPLAY "RECORD " I-X " THE SAME"
               ELSE
                   DISPLAY "RECORD " I-X " NOT THE SAME"
               END-IF
           END-PERFORM
           CLOSE F G
           STOP RUN.
