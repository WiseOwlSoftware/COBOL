*>--- conformance-case
*> id: exception_name_of_no_standard_and_no_implementor_form
*> rules: [2002-GR-14.5.12.1-p6, 2014-GR-14.6.12.1-p6]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.5.12.1 p6: "The level-3 exception-names for implementor-defined exceptions are defined by the implementor by
*> creating an exception-name" that starts with EC-IMP-. EC-WIDGET is in no row of table 14 and starts with neither
*> EC-IMP- nor EC-USER-, so it is no exception-name in any implementation, and the TURN directive that names it is
*> illegal; a compiler that accepts it fails. The later text has the same rule: §2014:14.6.12.1 p6.
>>TURN EC-WIDGET CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. RTURN.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "X"
    STOP RUN.
