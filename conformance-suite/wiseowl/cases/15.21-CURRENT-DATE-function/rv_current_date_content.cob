      *>--- conformance-case
      *> id: rv_current_date_content
      *> rules: [RV-15.21.1-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 15.21.1: CURRENT-DATE returns the date, the
      *> time and the offset from UTC. Why it can fail: the date and
      *> time are compared with ACCEPT, the offset with its sign and
      *> range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVCURDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC 9(8).
       01 D2 PIC 9(8).
       01 T1 PIC 9(8).
       01 T2 PIC 9(8).
       01 CD PIC X(21).
       01 L PIC 9(3).
       01 L-E PIC ZZ9.
       01 HH PIC 99.
       01 OKD PIC X VALUE "N".
       01 OKT PIC X VALUE "N".
       PROCEDURE DIVISION.
           PERFORM 3 TIMES
               ACCEPT D1 FROM DATE YYYYMMDD
               ACCEPT T1 FROM TIME
               MOVE FUNCTION CURRENT-DATE TO CD
               ACCEPT T2 FROM TIME
               ACCEPT D2 FROM DATE YYYYMMDD
               IF D1 = D2 AND CD(1:8) = D1 MOVE "Y" TO OKD END-IF
               IF CD(9:4) >= T1(1:4) AND CD(9:4) <= T2(1:4)
                   MOVE "Y" TO OKT
               END-IF
           END-PERFORM
           MOVE FUNCTION LENGTH(FUNCTION CURRENT-DATE) TO L
           MOVE L TO L-E
           DISPLAY "LEN=" L-E
           DISPLAY "DATE=" OKD " TIME=" OKT
           IF CD(1:16) IS NUMERIC AND CD(18:4) IS NUMERIC
               DISPLAY "DIGITS=Y"
           END-IF
           MOVE CD(18:2) TO HH
           IF (CD(17:1) = "+" AND HH <= 13 AND CD(20:2) <= "59")
             OR (CD(17:1) = "-" AND HH <= 12 AND CD(20:2) <= "59")
             OR (CD(17:1) = "0" AND CD(18:4) = "0000")
               DISPLAY "OFFSET=Y"
           END-IF
           STOP RUN.
