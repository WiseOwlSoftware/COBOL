      *>--- conformance-case
      *> id: 1985-GR-VI_3_1-p1-control-85
      *> rules: [1985-GR-VI.3.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.3.1 p1: "The Identification Division is required in a
      *> COBOL source program." The division stands first. The control
      *> of 1985-GR-VI_3_1-p1-header-85 and
      *> 1985-GR-VI_3_1-p1-division-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDREQ.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "IDENTIFIED".
           STOP RUN.
