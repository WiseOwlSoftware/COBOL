      *>--- conformance-case
      *> id: e85-sort-duplicates-of-two-keys
      *> rules: [1985-GR-XI.4.4.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.4 GR3: "If the DUPLICATES phrase is specified and
      *> the contents of all the key data items associated with one data
      *> record are equal to the contents of the corresponding key data
      *> items associated with one or more other data records, then the
      *> order of return of these records is: ... b. The order in which
      *> these records are released by an input procedure".
      *> The keys are K1, equal in every record, and K2; T is no key.
      *> 129, 118, 127, 116 are released. K2 puts 118 and 116 before
      *> 129 and 127; the records equal in both keys keep the order of
      *> release: 118, 116, 129, 127.
      *> Fails if the order of release decides as soon as the first key
      *> is equal (129 first), or if T takes part (116 first).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85SRT2K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "E85SRT2K.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-R.
           05  K1 PIC 9.
           05  K2 PIC 9.
           05  T PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SF ON ASCENDING KEY K1 K2
               WITH DUPLICATES IN ORDER
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       IN-S SECTION.
       I1.
           MOVE "129" TO S-R.
           RELEASE S-R.
           MOVE "118" TO S-R.
           RELEASE S-R.
           MOVE "127" TO S-R.
           RELEASE S-R.
           MOVE "116" TO S-R.
           RELEASE S-R.
       OUT-S SECTION.
       O1.
           RETURN SF AT END GO TO O2.
           DISPLAY S-R.
           GO TO O1.
       O2.
           EXIT.
