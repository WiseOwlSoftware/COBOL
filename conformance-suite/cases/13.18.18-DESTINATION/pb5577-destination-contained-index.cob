      *>--- conformance-case
      *> id: pb5577-destination-contained-index
      *> rules: [GR-13.18.18.4-6, GR-13.18.27.4-2]
      *> accept: [2002, 2014, 2023]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The container's GLOBAL R writes DESTINATION G-OUT(IX), IX an
      *> index-name of a GLOBAL table (a global name, ISO
      *> §2023:8.4.6.2.2), which the container sets to 2. The contained
      *> program validates R: A ("AB") is valid, so its content moves to
      *> G-OUT(2) (§2023:13.18.18.4 GR6) through the container's index
      *> (kb/Work PB5577 review R2-1's sibling sweep).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577XO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R GLOBAL.
          05 A PIC X(2) DEFAULT "QQ" DESTINATION G-OUT(IX).
       01 G-T GLOBAL.
          05 G-OUT PIC X(2) OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
           MOVE ALL "-" TO G-T
           SET IX TO 2
           CALL "PB5577XI"
           DISPLAY "OUTER " G-T
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577XI.
       PROCEDURE DIVISION.
           MOVE "AB" TO A
           VALIDATE R
           GOBACK.
       END PROGRAM PB5577XI.
       END PROGRAM PB5577XO.
