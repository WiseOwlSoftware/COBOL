      *>--- conformance-case
      *> id: 2014-SR-14_9_36_2-12
      *> rules: [SR-14.9.40.3-12, 2014-SR-14.9.36.2-12,
      *>    2002-SR-14.8.36.2-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sort_using_indexed_sequential_access
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR12 (§2014:14.9.36.2 SR12, §2002:14.8.36.2
      *> SR12): "If file-name-2 references a relative or an indexed file,
      *> its access mode shall be sequential or dynamic." X is an indexed
      *> file of random access.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTUIDXR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtuidxr.tmp".
           SELECT X ASSIGN TO "srtuidxrx.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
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
<<         SORT SW ON DESCENDING KEY SR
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
