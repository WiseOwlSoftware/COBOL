      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-18
      *> rules: [2002-GR-13.16.38.3-18, 2014-GR-13.18.40.3-18]
      *> accept: [2002, 2014]
      *> requires: [A.4.9, A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR18: "The PICTURE clause takes effect during
      *> the format validation stage of the execution of a VALIDATE
      *> statement that refers directly or indirectly to the subject of
      *> the entry". The item has the picture 999 with the LOCALE
      *> phrase and the content 12A. No locale takes the letter A as a
      *> digit. The VALIDATE statement refers to the item through its
      *> group, and the VALIDATE-STATUS clause for an error of FORMAT
      *> stores E.
      *> A compiler that does not check the content against the picture
      *> leaves the space, and one that checks it in another stage does
      *> not store E either.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-NUM    PIC 999 LOCALE SIZE 3.
       01 WS-STATUS.
          05 WS-ST1    PIC X VALUE SPACE
             VALIDATE-STATUS IS "E" WHEN ERROR
             ON FORMAT FOR WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "12A" TO WS-REC
           VALIDATE WS-REC
           DISPLAY "NUM:" WS-ST1
           STOP RUN.
