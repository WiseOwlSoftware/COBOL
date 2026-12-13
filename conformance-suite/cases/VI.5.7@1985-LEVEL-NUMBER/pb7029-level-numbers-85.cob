      *>--- conformance-case
      *> id: pb7029-level-numbers-85
      *> rules: [1985-SR-VI.5.7.3-1, 1985-SR-VI.5.7.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.7.3 SR1, "A level-number is required as the first element in each data description
      *> entry", and SR2, "Data description entries subordinate to a CD, FD, or SD entry must have
      *> level-numbers with the values 01 through, 49, 66, or 88." Every entry below begins with its
      *> level-number; the FD's record uses 01, 02, 05, 49, then 66 and 88 (a RENAMES and a condition-name
      *> entry); Working-Storage uses 01 through 49 in a chain of groups, 66, 77 and 88. The FD's file is
      *> not opened. Expected (Working-Storage, which the program shows): LV-1 reads "ABCD"; the item
      *> renamed by LV-R, LV-3B THRU LV-2B, reads "BCD"; the condition-name LV-DEEP of the level 49 item
      *> LV-49 is true for "Z" and false for "Y"; the 77 level item holds "S".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEVELNUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LV-FILE ASSIGN TO "pb7029lv.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  LV-FILE.
       01  FL-REC.
           02  FL-A PIC X.
               88  FL-A-YES VALUE "Y".
           02  FL-B.
               05  FL-C PIC X.
               05  FL-D.
                   49  FL-E PIC X.
       66  FL-AC RENAMES FL-A THRU FL-C.
       WORKING-STORAGE SECTION.
       77  LV-77 PIC X VALUE "S".
       01  LV-1.
           02  LV-2A.
               03  LV-3A PIC X VALUE "A".
               03  LV-3B PIC X VALUE "B".
           02  LV-2B PIC XX VALUE "CD".
       66  LV-R RENAMES LV-3B THRU LV-2B.
       01  LV-DEEP-REC.
           05  LV-5.
               10  LV-10.
                   15  LV-15.
                       20  LV-20.
                           25  LV-25.
                               30  LV-30.
                                   35  LV-35.
                                       40  LV-40.
                                           45  LV-45.
                                               49  LV-49 PIC X.
                                                   88  LV-DEEP
                                                       VALUE "Z".
       PROCEDURE DIVISION.
       P1.
           DISPLAY LV-1.
           DISPLAY LV-R.
           MOVE "Z" TO LV-49.
           IF LV-DEEP DISPLAY "Z DEEP" ELSE DISPLAY "Z NOT DEEP".
           MOVE "Y" TO LV-49.
           IF LV-DEEP DISPLAY "Y DEEP" ELSE DISPLAY "Y NOT DEEP".
           DISPLAY LV-77.
           STOP RUN.
