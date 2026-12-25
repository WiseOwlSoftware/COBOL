      *>--- conformance-case
      *> id: suite02_national_sequence_native
      *> rules: [2002-GR-12.2.6.3-7, 2014-GR-12.3.6.3-7, GR-12.3.7.4-7]
      *> accept: {from: 2002}
      *> requires: [A.3-41]
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.4 GR7 d) (§2014:12.3.6.3 GR7 and §2002:12.2.6.3
      *> GR7 the same): with NATIVE in a national alphabet "the native
      *> national coded character set and native national collating
      *> sequence are referenced".
      *> What the native order is, the implementor says; but it is the
      *> order of the national keys of a file without a COLLATING
      *> SEQUENCE clause (§2023:12.4.5.7.4 GR5): G. The national keys
      *> of F have the sequence REV, c b M A 1, but for the key FK,
      *> which has NAT, a national alphabet that is NATIVE. The two
      *> files have the same five keys and give them in one order.
      *> Fails if NATIVE is ignored and FK has the sequence REV: b is
      *> after c in it, and M before A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7BNN1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV FOR NATIONAL IS N"c" N"b" N"M" N"A" N"1"
           ALPHABET NAT FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "R7BNN1F.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK
               COLLATING SEQUENCE FOR NATIONAL IS REV
               COLLATING SEQUENCE OF FK IS NAT.
           SELECT G ASSIGN TO "R7BNN1G.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS GK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05  FK PIC N.
       FD  G.
       01  GR.
           05  GK PIC N.
       WORKING-STORAGE SECTION.
       01  T GROUP-USAGE NATIONAL VALUE N"MA1cb".
           05  E PIC N OCCURS 5 TIMES.
       01  I PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F G
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               MOVE E (I) TO FK GK
               WRITE FR INVALID KEY DISPLAY "INVALID KEY" END-WRITE
               WRITE GR INVALID KEY DISPLAY "INVALID KEY" END-WRITE
           END-PERFORM
           CLOSE F G
           OPEN INPUT F G
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               READ F NEXT RECORD AT END DISPLAY "AT END" END-READ
               READ G NEXT RECORD AT END DISPLAY "AT END" END-READ
               IF FK = GK DISPLAY "THE SAME"
               ELSE DISPLAY "ANOTHER" END-IF
           END-PERFORM
           CLOSE F G
           STOP RUN.
