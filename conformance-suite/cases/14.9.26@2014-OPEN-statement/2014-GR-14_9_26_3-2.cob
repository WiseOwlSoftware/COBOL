      *>--- conformance-case
      *> id: 2014-GR-14_9_26_3-2
      *> rules: [2014-GR-14.9.26.3-2, 2014-GR-9.1.14-p5,
      *>    2002-GR-9.1.14-p5, 2002-GR-14.8.26.3-2,
      *>    2014-GR-14.9.26.3-21, GR-14.9.27.4-4, 2002-GR-14.8.26.3-21,
      *>    GR-9.1.15-2, 2014-GR-9.1.14-2, 2002-GR-9.1.14-2,
      *>    GR-9.1.15-3, 2002-GR-9.1.14-3, 2014-GR-9.1.14-3]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-34, A.4.7]
      *> source-format: fixed
      *>---
      *> §2014:14.9.26.3 GR2 (OPEN statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT056T20.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FE ASSIGN TO "d056t20.dat"
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS SE.
           SELECT FR ASSIGN TO "d056t20.dat"
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS SR.
           SELECT FS ASSIGN TO "d056t20.dat"
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS SS.
       DATA DIVISION.
       FILE SECTION.
       FD FE.
       01 FE-REC PIC X(4).
       FD FR.
       01 FR-REC PIC X(4).
       FD FS.
       01 FS-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 SE PIC XX.
       01 SR PIC XX.
       01 SS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FS.
           WRITE FS-REC FROM "SEED".
           CLOSE FS.
           OPEN EXTEND SHARING WITH NO OTHER FE.
           OPEN EXTEND SHARING WITH NO OTHER FR.
           DISPLAY "NE-NE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH NO OTHER FE.
           OPEN I-O SHARING WITH NO OTHER FR.
           DISPLAY "NE-NU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH NO OTHER FE.
           OPEN INPUT SHARING WITH NO OTHER FR.
           DISPLAY "NE-NI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH NO OTHER FE.
           OPEN OUTPUT SHARING WITH NO OTHER FR.
           DISPLAY "NE-NO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH NO OTHER FE.
           OPEN EXTEND SHARING WITH READ ONLY FR.
           DISPLAY "NE-RE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH NO OTHER FE.
           OPEN I-O SHARING WITH READ ONLY FR.
           DISPLAY "NE-RU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH NO OTHER FE.
           OPEN INPUT SHARING WITH READ ONLY FR.
           DISPLAY "NE-RI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH NO OTHER FE.
           OPEN OUTPUT SHARING WITH READ ONLY FR.
           DISPLAY "NE-RO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH NO OTHER FE.
           OPEN EXTEND SHARING WITH ALL OTHER FR.
           DISPLAY "NE-AE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH NO OTHER FE.
           OPEN I-O SHARING WITH ALL OTHER FR.
           DISPLAY "NE-AU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH NO OTHER FE.
           OPEN INPUT SHARING WITH ALL OTHER FR.
           DISPLAY "NE-AI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH NO OTHER FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FR.
           DISPLAY "NE-AO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH NO OTHER FE.
           OPEN EXTEND SHARING WITH NO OTHER FR.
           DISPLAY "NU-NE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH NO OTHER FE.
           OPEN I-O SHARING WITH NO OTHER FR.
           DISPLAY "NU-NU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH NO OTHER FE.
           OPEN INPUT SHARING WITH NO OTHER FR.
           DISPLAY "NU-NI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH NO OTHER FE.
           OPEN OUTPUT SHARING WITH NO OTHER FR.
           DISPLAY "NU-NO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH NO OTHER FE.
           OPEN EXTEND SHARING WITH READ ONLY FR.
           DISPLAY "NU-RE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH NO OTHER FE.
           OPEN I-O SHARING WITH READ ONLY FR.
           DISPLAY "NU-RU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH NO OTHER FE.
           OPEN INPUT SHARING WITH READ ONLY FR.
           DISPLAY "NU-RI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH NO OTHER FE.
           OPEN OUTPUT SHARING WITH READ ONLY FR.
           DISPLAY "NU-RO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH NO OTHER FE.
           OPEN EXTEND SHARING WITH ALL OTHER FR.
           DISPLAY "NU-AE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH NO OTHER FE.
           OPEN I-O SHARING WITH ALL OTHER FR.
           DISPLAY "NU-AU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH NO OTHER FE.
           OPEN INPUT SHARING WITH ALL OTHER FR.
           DISPLAY "NU-AI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH NO OTHER FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FR.
           DISPLAY "NU-AO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH NO OTHER FE.
           OPEN EXTEND SHARING WITH NO OTHER FR.
           DISPLAY "NI-NE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH NO OTHER FE.
           OPEN I-O SHARING WITH NO OTHER FR.
           DISPLAY "NI-NU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH NO OTHER FE.
           OPEN INPUT SHARING WITH NO OTHER FR.
           DISPLAY "NI-NI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH NO OTHER FE.
           OPEN OUTPUT SHARING WITH NO OTHER FR.
           DISPLAY "NI-NO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH NO OTHER FE.
           OPEN EXTEND SHARING WITH READ ONLY FR.
           DISPLAY "NI-RE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH NO OTHER FE.
           OPEN I-O SHARING WITH READ ONLY FR.
           DISPLAY "NI-RU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH NO OTHER FE.
           OPEN INPUT SHARING WITH READ ONLY FR.
           DISPLAY "NI-RI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH NO OTHER FE.
           OPEN OUTPUT SHARING WITH READ ONLY FR.
           DISPLAY "NI-RO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH NO OTHER FE.
           OPEN EXTEND SHARING WITH ALL OTHER FR.
           DISPLAY "NI-AE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH NO OTHER FE.
           OPEN I-O SHARING WITH ALL OTHER FR.
           DISPLAY "NI-AU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH NO OTHER FE.
           OPEN INPUT SHARING WITH ALL OTHER FR.
           DISPLAY "NI-AI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH NO OTHER FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FR.
           DISPLAY "NI-AO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH NO OTHER FE.
           OPEN EXTEND SHARING WITH NO OTHER FR.
           DISPLAY "NO-NE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH NO OTHER FE.
           OPEN I-O SHARING WITH NO OTHER FR.
           DISPLAY "NO-NU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH NO OTHER FE.
           OPEN INPUT SHARING WITH NO OTHER FR.
           DISPLAY "NO-NI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH NO OTHER FE.
           OPEN OUTPUT SHARING WITH NO OTHER FR.
           DISPLAY "NO-NO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH NO OTHER FE.
           OPEN EXTEND SHARING WITH READ ONLY FR.
           DISPLAY "NO-RE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH NO OTHER FE.
           OPEN I-O SHARING WITH READ ONLY FR.
           DISPLAY "NO-RU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH NO OTHER FE.
           OPEN INPUT SHARING WITH READ ONLY FR.
           DISPLAY "NO-RI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH NO OTHER FE.
           OPEN OUTPUT SHARING WITH READ ONLY FR.
           DISPLAY "NO-RO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH NO OTHER FE.
           OPEN EXTEND SHARING WITH ALL OTHER FR.
           DISPLAY "NO-AE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH NO OTHER FE.
           OPEN I-O SHARING WITH ALL OTHER FR.
           DISPLAY "NO-AU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH NO OTHER FE.
           OPEN INPUT SHARING WITH ALL OTHER FR.
           DISPLAY "NO-AI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH NO OTHER FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FR.
           DISPLAY "NO-AO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH READ ONLY FE.
           OPEN EXTEND SHARING WITH NO OTHER FR.
           DISPLAY "RE-NE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH READ ONLY FE.
           OPEN I-O SHARING WITH NO OTHER FR.
           DISPLAY "RE-NU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH READ ONLY FE.
           OPEN INPUT SHARING WITH NO OTHER FR.
           DISPLAY "RE-NI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH READ ONLY FE.
           OPEN OUTPUT SHARING WITH NO OTHER FR.
           DISPLAY "RE-NO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH READ ONLY FE.
           OPEN EXTEND SHARING WITH READ ONLY FR.
           DISPLAY "RE-RE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH READ ONLY FE.
           OPEN I-O SHARING WITH READ ONLY FR.
           DISPLAY "RE-RU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH READ ONLY FE.
           OPEN INPUT SHARING WITH READ ONLY FR.
           DISPLAY "RE-RI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH READ ONLY FE.
           OPEN OUTPUT SHARING WITH READ ONLY FR.
           DISPLAY "RE-RO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH READ ONLY FE.
           OPEN EXTEND SHARING WITH ALL OTHER FR.
           DISPLAY "RE-AE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH READ ONLY FE.
           OPEN I-O SHARING WITH ALL OTHER FR.
           DISPLAY "RE-AU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH READ ONLY FE.
           OPEN INPUT SHARING WITH ALL OTHER FR.
           DISPLAY "RE-AI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH READ ONLY FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FR.
           DISPLAY "RE-AO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH READ ONLY FE.
           OPEN EXTEND SHARING WITH NO OTHER FR.
           DISPLAY "RU-NE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH READ ONLY FE.
           OPEN I-O SHARING WITH NO OTHER FR.
           DISPLAY "RU-NU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH READ ONLY FE.
           OPEN INPUT SHARING WITH NO OTHER FR.
           DISPLAY "RU-NI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH READ ONLY FE.
           OPEN OUTPUT SHARING WITH NO OTHER FR.
           DISPLAY "RU-NO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH READ ONLY FE.
           OPEN EXTEND SHARING WITH READ ONLY FR.
           DISPLAY "RU-RE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH READ ONLY FE.
           OPEN I-O SHARING WITH READ ONLY FR.
           DISPLAY "RU-RU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH READ ONLY FE.
           OPEN INPUT SHARING WITH READ ONLY FR.
           DISPLAY "RU-RI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH READ ONLY FE.
           OPEN OUTPUT SHARING WITH READ ONLY FR.
           DISPLAY "RU-RO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH READ ONLY FE.
           OPEN EXTEND SHARING WITH ALL OTHER FR.
           DISPLAY "RU-AE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH READ ONLY FE.
           OPEN I-O SHARING WITH ALL OTHER FR.
           DISPLAY "RU-AU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH READ ONLY FE.
           OPEN INPUT SHARING WITH ALL OTHER FR.
           DISPLAY "RU-AI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH READ ONLY FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FR.
           DISPLAY "RU-AO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH READ ONLY FE.
           OPEN EXTEND SHARING WITH NO OTHER FR.
           DISPLAY "RI-NE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH READ ONLY FE.
           OPEN I-O SHARING WITH NO OTHER FR.
           DISPLAY "RI-NU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH READ ONLY FE.
           OPEN INPUT SHARING WITH NO OTHER FR.
           DISPLAY "RI-NI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH READ ONLY FE.
           OPEN OUTPUT SHARING WITH NO OTHER FR.
           DISPLAY "RI-NO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH READ ONLY FE.
           OPEN EXTEND SHARING WITH READ ONLY FR.
           DISPLAY "RI-RE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH READ ONLY FE.
           OPEN I-O SHARING WITH READ ONLY FR.
           DISPLAY "RI-RU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH READ ONLY FE.
           OPEN INPUT SHARING WITH READ ONLY FR.
           DISPLAY "RI-RI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH READ ONLY FE.
           OPEN OUTPUT SHARING WITH READ ONLY FR.
           DISPLAY "RI-RO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH READ ONLY FE.
           OPEN EXTEND SHARING WITH ALL OTHER FR.
           DISPLAY "RI-AE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH READ ONLY FE.
           OPEN I-O SHARING WITH ALL OTHER FR.
           DISPLAY "RI-AU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH READ ONLY FE.
           OPEN INPUT SHARING WITH ALL OTHER FR.
           DISPLAY "RI-AI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH READ ONLY FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FR.
           DISPLAY "RI-AO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH READ ONLY FE.
           OPEN EXTEND SHARING WITH NO OTHER FR.
           DISPLAY "RO-NE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH READ ONLY FE.
           OPEN I-O SHARING WITH NO OTHER FR.
           DISPLAY "RO-NU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH READ ONLY FE.
           OPEN INPUT SHARING WITH NO OTHER FR.
           DISPLAY "RO-NI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH READ ONLY FE.
           OPEN OUTPUT SHARING WITH NO OTHER FR.
           DISPLAY "RO-NO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH READ ONLY FE.
           OPEN EXTEND SHARING WITH READ ONLY FR.
           DISPLAY "RO-RE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH READ ONLY FE.
           OPEN I-O SHARING WITH READ ONLY FR.
           DISPLAY "RO-RU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH READ ONLY FE.
           OPEN INPUT SHARING WITH READ ONLY FR.
           DISPLAY "RO-RI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH READ ONLY FE.
           OPEN OUTPUT SHARING WITH READ ONLY FR.
           DISPLAY "RO-RO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH READ ONLY FE.
           OPEN EXTEND SHARING WITH ALL OTHER FR.
           DISPLAY "RO-AE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH READ ONLY FE.
           OPEN I-O SHARING WITH ALL OTHER FR.
           DISPLAY "RO-AU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH READ ONLY FE.
           OPEN INPUT SHARING WITH ALL OTHER FR.
           DISPLAY "RO-AI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH READ ONLY FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FR.
           DISPLAY "RO-AO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH ALL OTHER FE.
           OPEN EXTEND SHARING WITH NO OTHER FR.
           DISPLAY "AE-NE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH ALL OTHER FE.
           OPEN I-O SHARING WITH NO OTHER FR.
           DISPLAY "AE-NU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH ALL OTHER FE.
           OPEN INPUT SHARING WITH NO OTHER FR.
           DISPLAY "AE-NI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH ALL OTHER FE.
           OPEN OUTPUT SHARING WITH NO OTHER FR.
           DISPLAY "AE-NO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH ALL OTHER FE.
           OPEN EXTEND SHARING WITH READ ONLY FR.
           DISPLAY "AE-RE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH ALL OTHER FE.
           OPEN I-O SHARING WITH READ ONLY FR.
           DISPLAY "AE-RU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH ALL OTHER FE.
           OPEN INPUT SHARING WITH READ ONLY FR.
           DISPLAY "AE-RI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH ALL OTHER FE.
           OPEN OUTPUT SHARING WITH READ ONLY FR.
           DISPLAY "AE-RO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH ALL OTHER FE.
           OPEN EXTEND SHARING WITH ALL OTHER FR.
           DISPLAY "AE-AE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH ALL OTHER FE.
           OPEN I-O SHARING WITH ALL OTHER FR.
           DISPLAY "AE-AU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH ALL OTHER FE.
           OPEN INPUT SHARING WITH ALL OTHER FR.
           DISPLAY "AE-AI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN EXTEND SHARING WITH ALL OTHER FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FR.
           DISPLAY "AE-AO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH ALL OTHER FE.
           OPEN EXTEND SHARING WITH NO OTHER FR.
           DISPLAY "AU-NE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH ALL OTHER FE.
           OPEN I-O SHARING WITH NO OTHER FR.
           DISPLAY "AU-NU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH ALL OTHER FE.
           OPEN INPUT SHARING WITH NO OTHER FR.
           DISPLAY "AU-NI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH ALL OTHER FE.
           OPEN OUTPUT SHARING WITH NO OTHER FR.
           DISPLAY "AU-NO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH ALL OTHER FE.
           OPEN EXTEND SHARING WITH READ ONLY FR.
           DISPLAY "AU-RE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH ALL OTHER FE.
           OPEN I-O SHARING WITH READ ONLY FR.
           DISPLAY "AU-RU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH ALL OTHER FE.
           OPEN INPUT SHARING WITH READ ONLY FR.
           DISPLAY "AU-RI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH ALL OTHER FE.
           OPEN OUTPUT SHARING WITH READ ONLY FR.
           DISPLAY "AU-RO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH ALL OTHER FE.
           OPEN EXTEND SHARING WITH ALL OTHER FR.
           DISPLAY "AU-AE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH ALL OTHER FE.
           OPEN I-O SHARING WITH ALL OTHER FR.
           DISPLAY "AU-AU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH ALL OTHER FE.
           OPEN INPUT SHARING WITH ALL OTHER FR.
           DISPLAY "AU-AI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN I-O SHARING WITH ALL OTHER FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FR.
           DISPLAY "AU-AO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH ALL OTHER FE.
           OPEN EXTEND SHARING WITH NO OTHER FR.
           DISPLAY "AI-NE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH ALL OTHER FE.
           OPEN I-O SHARING WITH NO OTHER FR.
           DISPLAY "AI-NU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH ALL OTHER FE.
           OPEN INPUT SHARING WITH NO OTHER FR.
           DISPLAY "AI-NI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH ALL OTHER FE.
           OPEN OUTPUT SHARING WITH NO OTHER FR.
           DISPLAY "AI-NO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH ALL OTHER FE.
           OPEN EXTEND SHARING WITH READ ONLY FR.
           DISPLAY "AI-RE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH ALL OTHER FE.
           OPEN I-O SHARING WITH READ ONLY FR.
           DISPLAY "AI-RU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH ALL OTHER FE.
           OPEN INPUT SHARING WITH READ ONLY FR.
           DISPLAY "AI-RI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH ALL OTHER FE.
           OPEN OUTPUT SHARING WITH READ ONLY FR.
           DISPLAY "AI-RO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH ALL OTHER FE.
           OPEN EXTEND SHARING WITH ALL OTHER FR.
           DISPLAY "AI-AE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH ALL OTHER FE.
           OPEN I-O SHARING WITH ALL OTHER FR.
           DISPLAY "AI-AU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH ALL OTHER FE.
           OPEN INPUT SHARING WITH ALL OTHER FR.
           DISPLAY "AI-AI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN INPUT SHARING WITH ALL OTHER FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FR.
           DISPLAY "AI-AO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FE.
           OPEN EXTEND SHARING WITH NO OTHER FR.
           DISPLAY "AO-NE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FE.
           OPEN I-O SHARING WITH NO OTHER FR.
           DISPLAY "AO-NU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FE.
           OPEN INPUT SHARING WITH NO OTHER FR.
           DISPLAY "AO-NI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FE.
           OPEN OUTPUT SHARING WITH NO OTHER FR.
           DISPLAY "AO-NO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FE.
           OPEN EXTEND SHARING WITH READ ONLY FR.
           DISPLAY "AO-RE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FE.
           OPEN I-O SHARING WITH READ ONLY FR.
           DISPLAY "AO-RU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FE.
           OPEN INPUT SHARING WITH READ ONLY FR.
           DISPLAY "AO-RI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FE.
           OPEN OUTPUT SHARING WITH READ ONLY FR.
           DISPLAY "AO-RO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FE.
           OPEN EXTEND SHARING WITH ALL OTHER FR.
           DISPLAY "AO-AE " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FE.
           OPEN I-O SHARING WITH ALL OTHER FR.
           DISPLAY "AO-AU " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FE.
           OPEN INPUT SHARING WITH ALL OTHER FR.
           DISPLAY "AO-AI " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FE.
           OPEN OUTPUT SHARING WITH ALL OTHER FR.
           DISPLAY "AO-AO " SE " " SR.
           IF SR = "00" CLOSE FR END-IF.
           CLOSE FE.
           STOP RUN.
