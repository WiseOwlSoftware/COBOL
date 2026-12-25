      *>--- conformance-case
      *> id: sort_using_indexed_sequential_access
      *> rules: [SR-14.9.40.3-12, 2014-SR-14.9.36.2-12,
      *>    2002-SR-14.8.36.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The legal program of 2014-SR-14_9_36_2-12: the access mode of
      *> the indexed USING file is sequential. §2023:14.9.40.3 SR12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTUIDXC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtuidxc.tmp".
           SELECT X ASSIGN TO "srtuidxcx.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XK.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC 9(4).
       FD X.
       01 XR.
          05 XK PIC XX.
          05 XV PIC XX.
       WORKING-STORAGE SECTION.
       01 E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT X
           MOVE "0101" TO XR
           WRITE XR
           MOVE "0202" TO XR
           WRITE XR
           CLOSE X
           SORT SW ON DESCENDING KEY SR
               USING X
               OUTPUT PROCEDURE IS SHOW
           STOP RUN.
       SHOW.
           PERFORM UNTIL E = "Y"
               RETURN SW
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY SR (1:4)
               END-RETURN
           END-PERFORM.
