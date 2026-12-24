      *>--- conformance-case
      *> id: validate_present_when_selects_the_items
      *> rules: [DOC-A.4.14-5]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:A.4.14 item 5: the PRESENT WHEN clause of a data
      *> description entry is optional, and a compiler that claims it
      *> gives it the effect of §2023:13.18.41.4 GR5: "If condition-2
      *> is false, the data item that is the subject of the entry and
      *> all data items subordinate to it are not processed at this
      *> and all subsequent stages of the execution of the VALIDATE
      *> statement." So a DESTINATION clause of an absent item moves
      *> nothing (§2023:14.9.50.4 GR6d is such a later stage).
      *>   1  KIND "N": NUM is present and TXT is not. OUT-NUM is 12,
      *>      OUT-TXT keeps its hyphens.
      *>   2  KIND "T": TXT is present and NUM is not. OUT-TXT is XYZ,
      *>      OUT-NUM keeps the 12 of run 1.
      *> Fails if the condition is not used: run 1 would show ABC and
      *> run 2 would show 34.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWSELECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IN-REC.
           05  KIND        PIC X.
           05  NUM         PIC 99 PRESENT WHEN KIND = "N"
                           DESTINATION OUT-NUM.
           05  TXT         PIC XXX PRESENT WHEN KIND = "T"
                           DESTINATION OUT-TXT.
       01  OUT-REC.
           05  OUT-NUM     PIC 99.
           05  OUT-TXT     PIC XXX.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE ALL "-" TO OUT-REC
           MOVE "N12ABC" TO IN-REC
           VALIDATE IN-REC
           DISPLAY "1 " OUT-REC
           MOVE "T34XYZ" TO IN-REC
           VALIDATE IN-REC
           DISPLAY "2 " OUT-REC
           STOP RUN.
