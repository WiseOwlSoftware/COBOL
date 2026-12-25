      *>--- conformance-case
      *> id: pb1192_relative_write_implementor_boundary_85
      *> rules: [GR-9.1.13.5-4, GR-14.9.51.4-29, GR-14.9.51.4-33,
      *>    DOC-A.1-107]
      *> accept: [85, 2002]
      *> requires: [A.3-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1192IB.
      *> kb/Work PB6903: NOT PORTABLE. This is the WiseOwl-only half of kb/Work PB1192's test; the portable half is
      *> pb1192_relative_write_boundary_85. §1985:VIII.1.3.4 (I-O Status = 24, cite.py --check) says "The implementor
      *> specifies the manner in which these boundaries are defined", and §2002:9.1.12.4 GR4 (cite.py --check) states
      *> the same condition, so which record number lies beyond the externally-defined boundaries is the implementor's. K600M
      *> and K3E9 below name numbers that are inside or beyond them only where the highest relative record number is
      *> WiseOwl's 2 147 483 647: a processor whose file reaches 3 000 000 000 answers '00' there (GnuCOBOL 3.2.0
      *> measured the same boundary class on pb5125: ABOVE=00, a multi-GiB file), and one whose file does not reach
      *> 600 000 000 answers '24' there. Neither departs from the text. No portable program names a record number every
      *> conforming implementation accepts or every one refuses, so the second compiler never runs this test; WiseOwl
      *> does, and its boundary witnesses stay here (the sibling pb5125_relative_write_key_range tests are withdrawn
      *> from the portable suite for the same reason, kb/Work PB6900).
      *>
      *> ISO/IEC 1989:2023 §2023:9.1.13.5 GR4 and §2023:14.9.51.4 GR29b /
      *> GR33 b) — the externally-defined boundary of a RELATIVE file,
      *> tested AT THE WRITE (kb/Work PB1192).
      *>
      *> §2023:9.1.13.5 GR4: "I-O status = 24. An attempt is made to write
      *> outside the externally-defined boundaries of a physical
      *> relative or indexed file. The implementor specifies the
      *> manner in which these boundaries are defined."
      *> §2023:14.9.51.4 GR33b: "When an attempt is made to write outside
      *> the externally defined boundaries of the file, the I-O status
      *> associated with the write file connector is set to '24'."
      *> GR29 b) of 2023 (and 2014) adds: "If the relative key data item contains a
      *> value that is less than 1 or greater than the highest relative
      *> record number permitted for the file, the execution of the WRITE
      *> statement is unsuccessful, and the I O status for the write
      *> file connector is set to '34'." That sentence is new in 2014
      *> (kb/Work PB5125): this COBOL-85 test takes the invalid key
      *> condition '24' for the same attempt (§1985:VIII.1.3.4 GRL2.3c,
      *> §1985:VIII.1.3.5); pb5125_relative_write_key_range witnesses 34.
      *> GR15: "If the execution of a WRITE statement is unsuccessful,
      *> the write operation does not take place, the content of the
      *> record area is unaffected".
      *>
      *> The implementor's determination (docs/CONFORMANCE.md
      *> DOC-A.1-107, kb/Work PB3333): the boundary of a relative file
      *> is the host file system's maximum file size, capped at 2^32
      *> pages of 4 096 bytes; an empty slot costs nothing (a record
      *> is one entry of a B+ tree keyed by its number); the highest
      *> relative record number permitted is 2 147 483 647.
      *>
      *> Why each leg can fail:
      *>  K600M - RRN 600 000 000 is inside the key's range and costs
      *>          one leaf entry: '00' and the NOT INVALID KEY branch.
      *>          The whole-store format answered '24' here (its image
      *>          counted a tag per empty slot, about 2.4 GB), and the
      *>          defect before it wrote '00' and failed at CLOSE.
      *>  K5    - an in-bounds key: '00', NOT INVALID KEY.
      *>  CLOSE1- the store holds TWO records; nothing is owed at the
      *>          CLOSE but the promotion of what the WRITEs wrote.
      *>  K3E9  - RRN 3 000 000 000 is above the highest permitted
      *>          number, so past the boundary the implementor defines:
      *>          '24', the invalid key condition, and the INVALID KEY
      *>          branch runs (GR33 b); below 2014, GR29 b)'s '34' is
      *>          not a rule). The CLOSE that follows completes normally.
      *>  READ1-3 - GR15's "does not take place": the file holds RRN 5
      *>          and RRN 600 000 000 in ascending order, then the
      *>          at-end '10'; a released 3E9 record would be read
      *>          instead. RVR still holds FIVE after K3E9 (record area
      *>          unaffected) and is overwritten by the READ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RV ASSIGN TO "pb1192ib.dat"
               ORGANIZATION RELATIVE ACCESS DYNAMIC
               RELATIVE KEY RK FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       FD RV.
       01 RVR PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9(18).
       01 BR PIC X(7).
       01  RK-E PIC ZZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RV.
           MOVE 600000000 TO RK.
           MOVE "BIG " TO RVR.
           MOVE "NONE" TO BR.
           WRITE RVR INVALID KEY MOVE "INVALID" TO BR
               NOT INVALID KEY MOVE "VALID" TO BR
           END-WRITE.
           DISPLAY "K600M=" FS " " BR.
           MOVE 5 TO RK.
           MOVE "FIVE" TO RVR.
           MOVE "NONE" TO BR.
           WRITE RVR INVALID KEY MOVE "INVALID" TO BR
               NOT INVALID KEY MOVE "VALID" TO BR
           END-WRITE.
           DISPLAY "K5=" FS " " BR.
           CLOSE RV.
           DISPLAY "CLOSE1=" FS.
           OPEN I-O RV.
           MOVE "FIVE" TO RVR.
           MOVE 3000000000 TO RK.
           MOVE "NONE" TO BR.
           WRITE RVR INVALID KEY MOVE "INVALID" TO BR
               NOT INVALID KEY MOVE "VALID" TO BR
           END-WRITE.
           DISPLAY "K3E9=" FS " " BR " " RVR.
           CLOSE RV.
           DISPLAY "CLOSE2=" FS.
           OPEN INPUT RV.
           MOVE SPACES TO RVR.
           READ RV NEXT RECORD AT END DISPLAY "READ1 AT END".
           MOVE RK TO RK-E
           DISPLAY "READ1=" FS " " RK-E " " RVR.
           READ RV NEXT RECORD AT END DISPLAY "READ2 AT END".
           MOVE RK TO RK-E
           DISPLAY "READ2=" FS " " RK-E " " RVR.
           READ RV NEXT RECORD AT END DISPLAY "READ3 AT END".
           DISPLAY "READ3=" FS.
           CLOSE RV.
           STOP RUN.
