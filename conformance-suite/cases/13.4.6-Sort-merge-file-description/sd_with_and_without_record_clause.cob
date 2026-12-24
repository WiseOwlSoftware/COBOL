      *>--- conformance-case
      *> id: sd_with_and_without_record_clause
      *> rules: [FMT-13.4.6.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.4.6.2: SD file-name-1 [ record-clause ] . S-A has the
      *> entry without the clause and S-B with it. Each file sorts
      *> three records of its own on a numeric key.
      *> Fails if one of the two forms is refused, or if the records
      *> of an SD are not the ones its SORT statement gets back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDFORM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-A ASSIGN TO "SDFORM1".
           SELECT S-B ASSIGN TO "SDFORM2".
       DATA DIVISION.
       FILE SECTION.
       SD  S-A.
       01  A-REC.
           05  A-KEY PIC 9.
           05  A-TXT PIC X(3).
       SD  S-B RECORD CONTAINS 4 CHARACTERS.
       01  B-REC.
           05  B-KEY PIC 9.
           05  B-TXT PIC X(3).
       WORKING-STORAGE SECTION.
       01  W-END PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT S-A ON ASCENDING KEY A-KEY
               INPUT PROCEDURE IS IN-A OUTPUT PROCEDURE IS OUT-A.
           SORT S-B ON DESCENDING KEY B-KEY
               INPUT PROCEDURE IS IN-B OUTPUT PROCEDURE IS OUT-B.
           STOP RUN.
       IN-A.
           MOVE "3aaa" TO A-REC. RELEASE A-REC.
           MOVE "1bbb" TO A-REC. RELEASE A-REC.
           MOVE "2ccc" TO A-REC. RELEASE A-REC.
       OUT-A.
           MOVE "N" TO W-END.
           PERFORM UNTIL W-END = "Y"
               RETURN S-A AT END MOVE "Y" TO W-END
                   NOT AT END DISPLAY "A " A-REC
               END-RETURN
           END-PERFORM.
       IN-B.
           MOVE "5ddd" TO B-REC. RELEASE B-REC.
           MOVE "4eee" TO B-REC. RELEASE B-REC.
           MOVE "6fff" TO B-REC. RELEASE B-REC.
       OUT-B.
           MOVE "N" TO W-END.
           PERFORM UNTIL W-END = "Y"
               RETURN S-B AT END MOVE "Y" TO W-END
                   NOT AT END DISPLAY "B " B-REC
               END-RETURN
           END-PERFORM.
