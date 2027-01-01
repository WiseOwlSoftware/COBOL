// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Reflection;
using System.Text.RegularExpressions;
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ <b>ONE MISTAKE GIVES ONE MESSAGE, IN EVERY STATEMENT.</b> An entry whose PICTURE, TYPE or SAME AS clause is refused tells nothing of
/// its item's class, category, usage or size, and ISO §2023:4.2.2 asks a compiler to say what the source got wrong. So a statement that
/// names the item draws no message about it: the entry's own is the one (<c>docs/rearchitecture/DESIGN-data-model.md</c> §2.7). The
/// other operands of the statement keep their messages.
/// <para>The sweep holds every operand position of every statement, and it is complete by the grammar:
/// <see cref="EveryOperandPositionOfEveryStatement_IsSwept"/> fails when a statement, or an operand position of one, has no form here.</para>
/// <para>⭐ THE EXPECTED VALUE IS NOT A LIST OF CODES. A message a form draws whatever conforming description its item has is no message
/// about the description (<c>CALL "Q" USING BY VALUE P</c> is refused in the CALL format it is written in, §2023:14.9.4.2). A message some conforming
/// description removes is one about the description, and with the description refused nobody can say it.</para>
/// </summary>
public sealed class RefusedOperandSweepTests
{
    /// <summary>The descriptions refused by a rule of their own, one per way an entry comes to tell nothing: a type-name and a SAME AS
    /// data-name that identify nothing (§2023:8.4.2.1), a character-string that is no PICTURE (§2023:13.18.40.3 SR12), one its USAGE clause
    /// contradicts (§2023:13.18.60.3 SR3), and an elementary entry with no PICTURE clause (§2023:13.16.3 SR8).</summary>
    private static readonly string[] Refused =
        ["01 P TYPE NOSUCH.", "01 P SAME AS NOSUCH.", "01 P PIC 9V9V9.", "01 P PIC X(4) USAGE COMP.", "01 P."];

    /// <summary>Conforming descriptions, one or more of every class of §2023:8.5.2.1 Table 2.</summary>
    private static readonly string[] Conforming =
    [
        "01 P PIC 9(3).", "01 P PIC X(3).", "01 P PIC A(3).", "01 P PIC ZZ9.", "01 P PIC N(3).", "01 P PIC 1(3).", "01 P USAGE FLOAT-SHORT.",
        "01 P USAGE INDEX.", "01 P USAGE POINTER.", "01 P USAGE PROGRAM-POINTER.", "01 P USAGE OBJECT REFERENCE.", "01 P. 05 P1 PIC X(3). 05 P2 PIC 9.",
    ];

    private const string Data2023 = """
        01 AN PIC X(5). 01 A1 PIC X. 01 A9 PIC X(9). 01 NA PIC N(5). 01 NU PIC 9(3). 01 NV PIC 9V9. 01 NE PIC ZZ9. 01 AL PIC A(3).
        01 BO PIC 1(8) USAGE BIT. 01 PTR USAGE POINTER. 01 PPT USAGE PROGRAM-POINTER. 01 OBR USAGE OBJECT REFERENCE.
        01 OBC USAGE OBJECT REFERENCE. 01 IDA USAGE INDEX. 01 FSH USAGE FLOAT-SHORT. 01 BIC USAGE BINARY-CHAR.
        01 GR. 05 GR1 PIC X(3). 05 GR2 PIC 9(3) COMP.
        01 GRN GROUP-USAGE NATIONAL. 05 GN1 PIC N(2).
        01 TA. 05 TE1 PIC 9(3) OCCURS 5 ASCENDING KEY TE1 INDEXED BY TI.
        01 BSX PIC X BASED.
        """;

    /// <summary>The items of the usages COBOL-2014 and COBOL-2023 introduce, and the function whose prototype a function-pointer names.</summary>
    private const string Prototype = "IDENTIFICATION DIVISION. FUNCTION-ID. FPROTO. DATA DIVISION. LINKAGE SECTION. 01 FR PIC 9. "
        + "PROCEDURE DIVISION RETURNING FR. F0. GOBACK. END FUNCTION FPROTO.";

    private const string Data2014 = "\n01 FPT USAGE FUNCTION-POINTER TO FPROTO.", DataOf2023 = "\n01 MT USAGE MESSAGE-TAG.";

    private const string Data1985 = """
        01 AN PIC X(5). 01 A1 PIC X. 01 A9 PIC X(9). 01 NU PIC 9(3). 01 NV PIC 9V9. 01 NE PIC ZZ9. 01 AL PIC A(3). 01 IDA USAGE INDEX.
        01 GR. 05 GR1 PIC X(3). 05 GR2 PIC 9(3) COMP.
        01 TA. 05 TE1 PIC 9(3) OCCURS 5 ASCENDING KEY TE1 INDEXED BY TI.
        """;

    /// <summary>What a form writes that COBOL-85 does not have, or that <see cref="Data1985"/> does not declare.</summary>
    private static readonly Regex Later = new(
        @"\b(FPT|MT|AS|NA|BO|PTR|PPT|OBR|OBC|GRN|FSH|BIC|BSX|N""|B""|FREE|ALLOCATE|RAISE|RAISING|INVOKE|VALIDATE|FUNCTION|RETURNING|VALUE|ADDRESS|LOCALE|NULL|SELF|"
        + @"BOOLEAN|NATIONAL|B-NOT|SIZE OF|LENGTH|CONTENT OF|IS|STATUS|SORT|ENTRY|PROGRAM|TRUE|INITIALIZE|EVALUATE|ACCEPT|DISPLAY|END-[A-Z]+)(?![\w-])");

    /// <summary>The operand positions: a statement each, with the refused item written at every <c>@</c>. The words beside it are the items of
    /// <see cref="Data2023"/>, each conforming where it stands for at least one description of the item.</summary>
    private static readonly string[] Forms = """
        ACCEPT @
        ACCEPT @ FROM DATE
        ACCEPT @ FROM TIME
        ACCEPT @ FROM ENVIRONMENT "HOME"
        ACCEPT AN FROM ENVIRONMENT @
        ACCEPT @ AT 0101
        ACCEPT AN AT @
        ACCEPT ( @ 1 ) AN
        ADD @ TO NU
        ADD 1 TO @
        ADD 1 NU GIVING @
        ADD CORRESPONDING @ TO GR
        ADD CORRESPONDING GR TO @
        SUBTRACT @ FROM NU
        SUBTRACT 1 FROM @
        SUBTRACT 1 FROM NU GIVING @
        MULTIPLY @ BY NU
        MULTIPLY 2 BY @
        MULTIPLY 2 BY NU GIVING @
        DIVIDE @ INTO NU
        DIVIDE 2 INTO @
        DIVIDE 2 INTO NU GIVING NU REMAINDER @
        DIVIDE 2 INTO NU GIVING @
        COMPUTE @ = 1
        COMPUTE @ = B"1"
        COMPUTE NU = @
        COMPUTE NU = @ + 1
        COMPUTE BO = @
        COMPUTE BO = B-NOT @
        CALL @
        CALL "Q" USING @
        CALL "Q" USING BY CONTENT @
        CALL "Q" USING BY VALUE @
        CALL "Q" RETURNING @
        CANCEL @
        DISPLAY @
        DISPLAY @ AT 0101
        DISPLAY AN AT @
        DISPLAY AN LINE @ COLUMN 1
        DISPLAY AN AT 0101 FOREGROUND-COLOR @ BACKGROUND-COLOR 1
        DISPLAY AN AT 0101 BACKGROUND-COLOR @
        DISPLAY ( @ 1 ) AN
        SET ENVIRONMENT @ TO AN
        SET ENVIRONMENT "HOME" TO @
        EVALUATE @ WHEN 1 CONTINUE END-EVALUATE
        EVALUATE @ WHEN "A" CONTINUE END-EVALUATE
        EVALUATE @ WHEN N"A" CONTINUE END-EVALUATE
        EVALUATE @ WHEN B"1" CONTINUE END-EVALUATE
        EVALUATE @ WHEN 1 THRU 2 CONTINUE END-EVALUATE
        EVALUATE NU WHEN @ CONTINUE END-EVALUATE
        EVALUATE AN WHEN @ CONTINUE END-EVALUATE
        EVALUATE NU WHEN 1 THRU @ CONTINUE END-EVALUATE
        EVALUATE AN WHEN "1" THRU @ CONTINUE END-EVALUATE
        EVALUATE TRUE WHEN @ CONTINUE END-EVALUATE
        EVALUATE @ WHEN TRUE CONTINUE END-EVALUATE
        EVALUATE @ WHEN NUMERIC CONTINUE END-EVALUATE
        EVALUATE @ WHEN POSITIVE CONTINUE END-EVALUATE
        EVALUATE @ WHEN > 1 CONTINUE END-EVALUATE
        FREE @
        ALLOCATE 5 CHARACTERS RETURNING @
        ALLOCATE @ CHARACTERS RETURNING PTR
        ALLOCATE BSX RETURNING @
        GO TO M0 DEPENDING ON @
        IF @ CONTINUE END-IF
        IF @ = 1 CONTINUE END-IF
        IF @ = 1.5 CONTINUE END-IF
        IF @ = "A" CONTINUE END-IF
        IF @ = N"A" CONTINUE END-IF
        IF @ = B"1" CONTINUE END-IF
        IF @ = SPACE CONTINUE END-IF
        IF @ = ZERO CONTINUE END-IF
        IF @ = NULL CONTINUE END-IF
        IF @ = AN CONTINUE END-IF
        IF @ = NU CONTINUE END-IF
        IF @ = NV CONTINUE END-IF
        IF @ = IDA CONTINUE END-IF
        IF @ = TI CONTINUE END-IF
        IF @ = PTR CONTINUE END-IF
        IF @ = OBR CONTINUE END-IF
        IF @ = BO CONTINUE END-IF
        IF @ = GR CONTINUE END-IF
        IF @ > GRN CONTINUE END-IF
        IF @ > @ CONTINUE END-IF
        IF @ = FSH CONTINUE END-IF
        IF @ NUMERIC CONTINUE END-IF
        IF @ ALPHABETIC CONTINUE END-IF
        IF @ BOOLEAN CONTINUE END-IF
        IF @ POSITIVE CONTINUE END-IF
        IF @ ZERO CONTINUE END-IF
        INITIALIZE @
        INITIALIZE @ REPLACING NUMERIC DATA BY 1
        INITIALIZE GR REPLACING NUMERIC DATA BY @
        INITIALIZE GR REPLACING ALPHANUMERIC DATA BY @
        INITIALIZE GR REPLACING NATIONAL DATA BY @
        INITIALIZE GR REPLACING BOOLEAN DATA BY @
        INITIALIZE GR REPLACING ALPHABETIC DATA BY @
        INITIALIZE GR REPLACING NUMERIC-EDITED DATA BY @
        INSPECT @ TALLYING NU FOR ALL "A"
        INSPECT @ TALLYING NU FOR ALL N"A"
        INSPECT @ REPLACING ALL "A" BY "B"
        INSPECT @ CONVERTING "AB" TO "CD"
        INSPECT AN TALLYING @ FOR ALL "A"
        INSPECT AN TALLYING NU FOR ALL @
        INSPECT AN TALLYING NU FOR ALL "A" AFTER INITIAL @
        INSPECT AN REPLACING ALL @ BY @
        INSPECT AN REPLACING CHARACTERS BY @
        INSPECT AN CONVERTING @ TO @
        MOVE @ TO AN
        MOVE @ TO AL
        MOVE @ TO NA
        MOVE @ TO NU
        MOVE @ TO NE
        MOVE @ TO BO
        MOVE @ TO GR
        MOVE @ TO GRN
        MOVE AN TO @
        MOVE AL TO @
        MOVE NA TO @
        MOVE NU TO @
        MOVE NV TO @
        MOVE NE TO @
        MOVE BO TO @
        MOVE GR TO @
        MOVE GRN TO @
        MOVE BIC TO @
        MOVE FSH TO @
        MOVE SPACE TO @
        MOVE ZERO TO @
        MOVE HIGH-VALUE TO @
        MOVE ALL "1" TO @
        MOVE ALL "A" TO @
        MOVE 1 TO @
        MOVE 1.5 TO @
        MOVE "A" TO @
        MOVE N"A" TO @
        MOVE B"1" TO @
        MOVE CORRESPONDING @ TO GR
        MOVE CORRESPONDING GR TO @
        MOVE @(1:1) TO AN
        MOVE @(1:1) TO NA
        MOVE AN(1:@) TO A9
        MOVE AN(@:1) TO A9
        MOVE TE1(@) TO NU
        PERFORM @ TIMES CONTINUE END-PERFORM
        PERFORM VARYING @ FROM 1 BY 1 UNTIL NU > 1 CONTINUE END-PERFORM
        PERFORM VARYING NU FROM @ BY 1 UNTIL NU > 1 CONTINUE END-PERFORM
        PERFORM VARYING NU FROM 1 BY @ UNTIL NU > 1 CONTINUE END-PERFORM
        PERFORM VARYING TI FROM @ BY 1 UNTIL NU > 1 CONTINUE END-PERFORM
        PERFORM VARYING TI FROM 1 BY @ UNTIL NU > 1 CONTINUE END-PERFORM
        PERFORM VARYING @ FROM TI BY 1 UNTIL NU > 1 CONTINUE END-PERFORM
        PERFORM VARYING NU FROM TI BY @ UNTIL NU > 1 CONTINUE END-PERFORM
        PERFORM UNTIL @ CONTINUE END-PERFORM
        RAISE @
        READ QF INTO @ AT END CONTINUE END-READ
        RELEASE SR FROM @
        RETURN SF INTO @ AT END CONTINUE END-RETURN
        WRITE QR FROM @
        WRITE QR AFTER @
        REWRITE QR FROM @
        SEARCH TE1 VARYING @ WHEN TE1(TI) = 1 CONTINUE END-SEARCH
        SEARCH ALL TE1 WHEN TE1(TI) = @ CONTINUE END-SEARCH
        SET @ TO TI
        SET @ TO IDA
        SET @ TO 1
        SET @ TO NU
        SET TI TO @
        SET IDA TO @
        SET TI UP BY @
        SET @ UP BY 1
        SET @ TO NULL
        SET @ TO PTR
        SET @ TO PPT
        SET @ TO OBR
        SET PTR TO @
        SET PPT TO @
        SET OBR TO @
        SET PTR UP BY @
        SET @ TO ADDRESS OF AN
        SET PTR TO ADDRESS OF @
        SET PPT TO ADDRESS OF PROGRAM @
        SET ADDRESS OF BSX TO @
        SET @ TO TRUE
        STRING @ DELIMITED SIZE INTO A9
        STRING @ DELIMITED SIZE INTO NA
        STRING AN DELIMITED @ INTO A9
        STRING AN DELIMITED SIZE INTO @
        STRING AN DELIMITED SIZE INTO A9 POINTER @
        UNSTRING @ DELIMITED "A" INTO AN
        UNSTRING AN DELIMITED @ INTO A9
        UNSTRING AN DELIMITED "A" INTO @
        UNSTRING AN DELIMITED "A" INTO A9 DELIMITER IN @
        UNSTRING AN DELIMITED "A" INTO A9 COUNT IN @
        UNSTRING AN DELIMITED "A" INTO A9 TALLYING IN @
        UNSTRING AN DELIMITED "A" INTO A9 POINTER @
        INVOKE @ "M"
        INVOKE OBR "M" USING @
        INVOKE OBR "M" RETURNING @
        ALLOCATE @
        STOP RUN WITH ERROR STATUS @
        STOP RUN @
        STOP RUN GIVING @
        SORT @ ASCENDING
        SORT TE1 ON ASCENDING KEY @
        IF @ OR BO = B"1" CONTINUE END-IF
        IF B-NOT @ CONTINUE END-IF
        SET @ UP BY 2
        SET SIZE OF @ TO 5
        SET CONTENT OF @ TO FARTHEST-FROM-ZERO
        IF @ IS IN-ARITHMETIC-RANGE CONTINUE END-IF
        IF @ IS FLOAT-INFINITY CONTINUE END-IF
        WRITE @
        REWRITE @
        START RL KEY > @
        READ RL KEY @
        GOBACK RAISING @
        EXIT PROGRAM RAISING @
        CALL "Q" USING BY REFERENCE @
        CALL PPT USING @
        VALIDATE @
        MOVE FUNCTION LENGTH(@) TO NU
        MOVE FUNCTION MAX(@ 1) TO NU
        MOVE FUNCTION MAX(@ "A") TO AN
        MOVE FUNCTION MAX(1 @) TO @
        MOVE FUNCTION ORD(@) TO NU
        MOVE FUNCTION NUMVAL(@) TO NU
        MOVE FUNCTION UPPER-CASE(@) TO AN
        MOVE FUNCTION INTEGER-OF-BOOLEAN(@) TO NU
        MOVE FUNCTION DISPLAY-OF(@) TO AN
        MOVE FUNCTION NATIONAL-OF(@) TO NA
        MOVE FUNCTION MOD(@ 2) TO NU
        MOVE FUNCTION SUM(@ 2) TO NU
        MOVE FUNCTION CONCAT(@ N"A") TO NA
        MOVE FUNCTION BOOLEAN-OF-INTEGER(@ 4) TO BO
        MOVE FUNCTION HIGHEST-ALGEBRAIC(@) TO NU
        MOVE FUNCTION TRIM(@) TO AN
        MOVE FUNCTION CHAR(@) TO @
        MOVE FUNCTION PI TO @
        STRING @ @ DELIMITED @ N"A" DELIMITED SIZE INTO NA
        SEARCH TE1 VARYING @ WHEN TE1(TI) = @ CONTINUE END-SEARCH
        SET @ TO ADDRESS OF PROGRAM "Q"
        SET @ TO ENTRY "Q"
        SET @ TO LOCALE LC_ALL
        SET ADDRESS OF @ UP BY 1
        SET LOCALE LC_ALL TO @
        MOVE @ TO AN NU NE
        MOVE AN TO @ A9 NA
        MOVE NU TO A9 @ NE
        ADD @ NU TO NV NE
        ADD 1 TO @ NU NV
        ADD NU @ GIVING NV
        SUBTRACT @ NU FROM NV
        MULTIPLY NU BY @ NV
        DIVIDE NU INTO @ NV
        COMPUTE @ NV = NU + 1
        COMPUTE NV = @ + NU
        DISPLAY @ AN NU
        CALL "Q" USING @ AN NU
        CALL "Q" USING BY CONTENT @ AN
        CALL "Q" USING BY CONTENT @ BY REFERENCE AN BY VALUE NU
        CALL "Q" USING AN RETURNING @
        CALL PPT USING @ AN
        INITIALIZE @ AN NU
        INITIALIZE @ GR REPLACING NUMERIC DATA BY NU ALPHANUMERIC DATA BY AN
        STRING @ AN DELIMITED SIZE INTO A9 POINTER NU
        UNSTRING @ DELIMITED AN INTO A9 AN TALLYING IN NU
        UNSTRING AN DELIMITED "A" INTO @ A9 COUNT IN NU
        INSPECT @ TALLYING NU FOR ALL AN
        INSPECT @ REPLACING ALL "A" BY A1
        INSPECT @ CONVERTING AN TO AN
        SET @ TI TO NU
        SET @ IDA TO TI
        IF @ = 1 AND NU = AN CONTINUE END-IF
        IF @ = NU OR AN = NA CONTINUE END-IF
        IF @ = NU OR AN CONTINUE END-IF
        EVALUATE @ ALSO NU WHEN 1 ALSO AN CONTINUE END-EVALUATE
        EVALUATE NU ALSO AN WHEN @ ALSO NU CONTINUE END-EVALUATE
        EVALUATE @ WHEN NU CONTINUE WHEN AN CONTINUE END-EVALUATE
        EVALUATE @ WHEN NU THRU NV CONTINUE END-EVALUATE
        PERFORM VARYING @ FROM NU BY NV UNTIL NU > AN CONTINUE END-PERFORM
        PERFORM VARYING NU FROM @ BY NV UNTIL NU > AN CONTINUE END-PERFORM
        PERFORM @ TIMES MOVE NU TO AN END-PERFORM
        MOVE AN(@:NU) TO A9
        MOVE TE1(@) TO AN NA
        MOVE FUNCTION MAX(@ NU AN) TO NV
        MOVE FUNCTION CONCAT(@ AN NU) TO A9
        MOVE FUNCTION MOD(@ NV) TO A9
        MOVE FUNCTION SUBSTITUTE(@ AN A9) TO A9
        MOVE FUNCTION UPPER-CASE(@) TO NU
        READ QF INTO @ AT END MOVE AN TO NU END-READ
        SEARCH TE1 VARYING @ WHEN TE1(TI) = NU MOVE AN TO A9 END-SEARCH
        SEARCH ALL TE1 WHEN TE1(TI) = @ MOVE AN TO A9 END-SEARCH
        INVOKE OBC "M" USING @ AN RETURNING NU
        INVOKE OBC AN USING @
        GO TO M0 M9 DEPENDING ON @
        CANCEL @ AN
        STRING AN DELIMITED SIZE INTO @ POINTER NU
        STRING AN DELIMITED A9 A9 DELIMITED AN INTO NA POINTER @
        STRING @ DELIMITED SIZE INTO A9 ON OVERFLOW MOVE AN TO NU END-STRING
        UNSTRING @ DELIMITED "A" INTO A9 ON OVERFLOW MOVE AN TO NU END-UNSTRING
        UNSTRING AN DELIMITED "A" INTO A9 DELIMITER @ COUNT NU POINTER NU
        UNSTRING AN DELIMITED "A" INTO A9 POINTER @ TALLYING NU
        CALL "Q" USING @ ON EXCEPTION MOVE AN TO NU END-CALL
        CALL "Q" USING @ RETURNING NU
        CALL @ USING AN NU
        CALL "Q" RETURNING @ ON EXCEPTION MOVE AN TO NU END-CALL
        CALL PPT USING @ ON EXCEPTION MOVE AN TO NU END-CALL
        ADD @ TO NU ON SIZE ERROR MOVE AN TO NU END-ADD
        COMPUTE @ = NU ON SIZE ERROR MOVE AN TO NU END-COMPUTE
        DIVIDE @ INTO NU GIVING NV REMAINDER NE
        DIVIDE NU INTO NV GIVING @ REMAINDER NE ON SIZE ERROR MOVE AN TO NU END-DIVIDE
        DIVIDE NU INTO NV GIVING NE REMAINDER @
        MULTIPLY @ BY NU ON SIZE ERROR MOVE AN TO NU END-MULTIPLY
        SUBTRACT @ FROM NU GIVING NV ON SIZE ERROR MOVE AN TO NU END-SUBTRACT
        ADD CORRESPONDING @ TO GR ON SIZE ERROR MOVE AN TO NU END-ADD
        READ QF INTO @ NOT AT END MOVE AN TO NU END-READ
        IF @ = 1 MOVE AN TO NU ELSE MOVE NU TO NV END-IF
        IF @ MOVE AN TO NU END-IF
        EVALUATE @ WHEN 1 MOVE AN TO NU WHEN OTHER MOVE NU TO NV END-EVALUATE
        EVALUATE NU WHEN @ MOVE AN TO NU WHEN OTHER MOVE NU TO NV END-EVALUATE
        PERFORM UNTIL @ = NU MOVE AN TO NU END-PERFORM
        PERFORM VARYING @ FROM 1 BY 1 UNTIL NU > 1 MOVE AN TO NU END-PERFORM
        PERFORM VARYING NU FROM 1 BY 1 UNTIL NU > 1 AFTER @ FROM NU BY NV UNTIL NU > 1 MOVE AN TO NU END-PERFORM
        SEARCH TE1 AT END MOVE NU TO NV WHEN TE1(TI) = @ MOVE AN TO NU END-SEARCH
        SEARCH ALL TE1 AT END MOVE AN TO NU WHEN TE1(TI) = @ MOVE AN TO A9 END-SEARCH
        ACCEPT @ AT LINE 1 ON EXCEPTION MOVE AN TO NU END-ACCEPT
        SET @ TI UP BY NU
        SET @ OBR TO NULL
        SET @ PTR TO NULL
        SET @ OBR TO OBC
        SET @ PTR TO ADDRESS OF AN
        SET @ PTR UP BY NU
        INVOKE OBR "M" USING @ AN RETURNING NU
        INVOKE OBC "M" USING AN NU RETURNING @
        MOVE FUNCTION LENGTH(@) TO AN NU
        MOVE FUNCTION NUMVAL(@) TO AN OBR
        MOVE @(NU:NV) TO AN
        MOVE AN(NU:@) TO NA
        INITIALIZE @ REPLACING NUMERIC DATA BY NU ALPHANUMERIC DATA BY AN
        INITIALIZE AN REPLACING NUMERIC DATA BY @ ALPHANUMERIC DATA BY NU
        ALLOCATE NU CHARACTERS RETURNING @
        FREE @ PTR PPT
        CANCEL AN @ NU
        RETURN SF INTO @ AT END MOVE AN TO NU END-RETURN
        ACCEPT NU AT LINE @
        DISPLAY AN AT COLUMN @
        ACCEPT SCN AT LINE @
        ACCEPT SCN AT COLUMN @
        ACCEPT SCN AT LINE @ COLUMN @ ON EXCEPTION MOVE AN TO NU END-ACCEPT
        ACCEPT SCN AT LINE FUNCTION ABS(@)
        DISPLAY SCN AT LINE @
        DISPLAY SCN AT COLUMN @
        DISPLAY SCN AT COLUMN @ LINE @ ON EXCEPTION MOVE AN TO NU END-DISPLAY
        DISPLAY SCN AT LINE NU COLUMN @
        DISPLAY SCN AT LINE TE1(@)
        DISPLAY SCN AT COLUMN FUNCTION ABS(@)
        DISPLAY SCN AT LINE OBC :: "M" (@)
        DISPLAY SCN AT COLUMN @ AS UNIVERSAL
        DISPLAY SCN AT LINE ADDRESS OF @
        DISPLAY ADDRESS OF @
        DISPLAY FUNCTION UPPER-CASE(@)
        DISPLAY @ :: "M"
        DISPLAY @ AS UNIVERSAL
        CALL "Q" USING ADDRESS OF @
        CALL PPT USING BY REFERENCE ADDRESS OF @
        CALL PPT USING BY CONTENT ADDRESS OF @
        CALL PPT USING BY VALUE ADDRESS OF @
        CALL PPT USING BY CONTENT @ B-AND BO
        IF PTR = ADDRESS OF @ CONTINUE END-IF
        IF PPT = ADDRESS OF PROGRAM @ CONTINUE END-IF
        IF FPT = ADDRESS OF FUNCTION @ CONTINUE END-IF
        EVALUATE ADDRESS OF @ WHEN PTR CONTINUE END-EVALUATE
        EVALUATE PTR WHEN ADDRESS OF @ CONTINUE END-EVALUATE
        EVALUATE @ B-AND BO WHEN B"1" CONTINUE END-EVALUATE
        EVALUATE BO WHEN @ B-AND BO CONTINUE END-EVALUATE
        EVALUATE @ = 1 WHEN TRUE CONTINUE END-EVALUATE
        EVALUATE TRUE WHEN @ = 1 CONTINUE END-EVALUATE
        EVALUATE NU WHEN > @ CONTINUE END-EVALUATE
        EVALUATE NU WHEN > @ AND < 5 CONTINUE END-EVALUATE
        EVALUATE NU WHEN > 1 AND < @ CONTINUE END-EVALUATE
        EVALUATE NU WHEN > 1 AND NOT < @ CONTINUE END-EVALUATE
        EVALUATE NU WHEN > 1 AND @ = 2 CONTINUE END-EVALUATE
        EVALUATE NU WHEN > 1 OR < @ CONTINUE END-EVALUATE
        EVALUATE NU WHEN > 1 XOR < @ CONTINUE END-EVALUATE
        IF NU = 1 AND < @ CONTINUE END-IF
        IF NU = 1 AND NOT < @ CONTINUE END-IF
        IF NU = 1 AND NOT @ = 2 CONTINUE END-IF
        IF NU = 1 OR @ CONTINUE END-IF
        IF NU = 1 XOR @ = 2 CONTINUE END-IF
        IF NU = 1 OR NU = 2 AND < @ CONTINUE END-IF
        IF NU = 1 XOR NU = 2 AND @ = 3 CONTINUE END-IF
        IF (@ = 1) CONTINUE END-IF
        IF NOT @ = 1 CONTINUE END-IF
        COMPUTE NU = (@ + 1) * 2
        COMPUTE NU = - @
        COMPUTE NU = + - @
        COMPUTE BO = (@ B-AND BO)
        COMPUTE BO = BO B-SHIFT-L @
        MOVE FUNCTION LENGTH(ADDRESS OF @) TO NU
        MOVE FUNCTION INTEGER-OF-BOOLEAN(@ B-AND BO) TO NU
        MOVE FUNCTION UPPER-CASE(AN)(@:1) TO A9
        COMPUTE NV = RANDOM(@)
        GOBACK RETURNING @
        EXIT PROGRAM RETURNING @
        MOVE LENGTH OF @ TO NU
        MOVE LENGTH OF FUNCTION UPPER-CASE(@) TO NU
        MOVE LENGTH OF OBC :: "M" (@) TO NU
        GOBACK WITH ERROR STATUS @
        INVOKE OBR @
        INVOKE OBR "M" USING BY REFERENCE @
        INVOKE OBR "M" USING BY VALUE @
        INVOKE OBR "M" USING BY CONTENT @
        INVOKE OBR "M" USING BY REFERENCE ADDRESS OF @
        INVOKE @ AS UNIVERSAL "M"
        INVOKE OBC :: "A" (@) "M"
        INVOKE FUNCTION MAX(@ @) "M"
        MOVE OBC :: "M" (@) TO NU
        MOVE @ :: "M" TO NU
        MOVE OBC :: "M" (AN)(@:1) TO AN
        MOVE ADDRESS OF @ TO AN
        MOVE @ AS UNIVERSAL TO AN
        MOVE AN TO ADDRESS OF @
        MOVE AN TO @ AS UNIVERSAL
        MOVE AN TO ADDRESS OF PROGRAM @
        MOVE AN TO ADDRESS OF FUNCTION @
        MULTIPLY NU BY FUNCTION ABS(@) GIVING NV
        MULTIPLY NU BY OBC :: "M" (@) GIVING NV
        COMPUTE NV = 1 + FUNCTION ABS(@)
        COMPUTE NV = 1 + @ :: "M"
        SET OBR TO @ AS UNIVERSAL
        SET @ AS UNIVERSAL TO NULL
        SET @ AS UNIVERSAL UP BY 1
        SET @ TO ADDRESS OF FUNCTION AN
        SET FPT TO ADDRESS OF FUNCTION @
        SET @ TO ENTRY AN
        SET PPT TO ENTRY @
        SET SIZE OF TE1 TO @
        SET @ ATTRIBUTE HIGHLIGHT ON
        INSPECT AN CONVERTING "A" TO "B" BEFORE INITIAL @
        INSPECT AN TALLYING NU FOR CHARACTERS BEFORE @
        INSPECT AN REPLACING CHARACTERS BY "A" AFTER @
        INSPECT AN REPLACING ALL "A" BY "B" BEFORE @
        MERGE SF ON ASCENDING KEY @ USING QF QS GIVING QT
        MERGE SF ON ASCENDING KEY SR USING @ QF GIVING QT
        MERGE SF ON ASCENDING KEY SR USING QF QS GIVING @
        MERGE @ ON ASCENDING KEY SR USING QF QS GIVING QT
        SORT SF ON ASCENDING KEY SR USING @ GIVING QT
        SORT SF ON ASCENDING KEY SR USING QF GIVING @
        SORT SF ON ASCENDING KEY @ USING QF GIVING QT
        OPEN INPUT @
        OPEN INPUT RETRY @ TIMES QF
        READ QF RETRY @ TIMES AT END CONTINUE END-READ
        WRITE QR RETRY @ TIMES
        REWRITE QR RETRY @ TIMES
        DELETE RL RECORD RETRY @ TIMES
        DELETE FILE QF RETRY FOR @ SECONDS
        RELEASE @
        START RL KEY > NU WITH LENGTH @
        SEARCH @ WHEN NU = 1 CONTINUE END-SEARCH
        SEARCH ALL @ WHEN TE1(TI) = 1 CONTINUE END-SEARCH
        SUBTRACT CORRESPONDING @ FROM GR
        SUBTRACT CORRESPONDING GR FROM @
        DIVIDE NU BY @ GIVING NV
        CONTINUE AFTER @ SECONDS
        PERFORM M9 @ TIMES
        PERFORM M9 UNTIL @ = 1
        PERFORM M9 VARYING @ FROM 1 BY 1 UNTIL NU > 1
        PERFORM M9 THRU M9 @ TIMES
        PERFORM VARYING NU FROM 1 BY 1 UNTIL @ > 1 CONTINUE END-PERFORM
        PERFORM M9 VARYING NU FROM 1 BY 1 UNTIL NU > 1 AFTER NV FROM @ BY 1 UNTIL @ > 1
        ENTRY "E" USING @
        ENTRY "E" USING BY REFERENCE @
        ENTRY "E" USING BY VALUE @
        SEND CO FROM @
        SEND CO FROM AN WITH @
        SEND CO FROM AN WITH EMI AFTER ADVANCING @ LINES
        RECEIVE CI MESSAGE INTO @
        DISABLE INPUT CI WITH KEY @
        ENABLE INPUT CI WITH KEY @
        RECEIVE FROM @ GIVING MT AN
        RECEIVE FROM MT GIVING @ AN
        RECEIVE FROM MT GIVING MT @
        RECEIVE FROM MT GIVING MT AN CONTINUE AFTER @ SECONDS
        SEND TO @ FROM AN RETURNING MT
        SEND TO "S" FROM @ RETURNING MT
        SEND TO "S" FROM AN RETURNING @
        IF NU = 1 AND NOT >= @ CONTINUE END-IF
        """.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);

    /// <summary>The messages of <paramref name="statements"/>, by statement, in a program whose item P is described by
    /// <paramref name="description"/>.</summary>
    private static Dictionary<int, List<string>> MessagesOf(int edition, string description, IReadOnlyList<string> statements)
    {
        string head = $"""
            >>SOURCE FORMAT IS FREE
            {(edition >= 2014 ? Prototype : "")}
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SWEEP.
            ENVIRONMENT DIVISION.
            {(edition >= 2014 ? "CONFIGURATION SECTION. REPOSITORY. FUNCTION FPROTO." : "")}
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
             SELECT QF ASSIGN "q".
             SELECT RL ASSIGN "r" ORGANIZATION RELATIVE ACCESS DYNAMIC RELATIVE KEY NU.
             SELECT SF ASSIGN "s".
             SELECT QS ASSIGN "t".
             SELECT QT ASSIGN "u".
            DATA DIVISION.
            FILE SECTION.
            FD QF. 01 QR PIC X(10).
            FD RL. 01 RR PIC X(10).
            FD QS. 01 QSR PIC X(10).
            FD QT. 01 QTR PIC X(10).
            SD SF. 01 SR PIC X(10).
            WORKING-STORAGE SECTION.
            {(edition == 85 ? Data1985 : Data2023) + (edition >= 2014 ? Data2014 : "") + (edition >= 2023 ? DataOf2023 : "")}
            {description}
            {(edition == 85 ? "COMMUNICATION SECTION. CD CI FOR INPUT. 01 CIR PIC X(87). CD CO FOR OUTPUT. 01 COR PIC X(23)."
                : "SCREEN SECTION. 01 SCN. 05 LINE 1 COLUMN 1 PIC X(5) USING AN.")}
            PROCEDURE DIVISION.
            M0.

            """.ReplaceLineEndings("\n");
        if (edition == 85) head = head[(head.IndexOf('\n') + 1)..];
        int first = head.Count(c => c == '\n') + 1;
        string source = head + string.Concat(statements.Select(s => s + ".\n")) + "M9. STOP RUN.\nEND PROGRAM SWEEP.\n";
        var byStatement = new Dictionary<int, List<string>>();
        foreach (var refusal in EditionHarness.Compile(source, edition, format: InitialReferenceFormat.Free).Diagnostics)
        {
            int line = int.Parse(Regex.Match(refusal.ToString(), @"\((\d+),\d+\): error").Groups[1].Value, System.Globalization.CultureInfo.InvariantCulture);
            if (!byStatement.TryGetValue(line - first, out var list)) byStatement[line - first] = list = [];
            list.Add($"{refusal.Code}: {refusal.Message}");
        }
        return byStatement;
    }

    private static HashSet<string> CodesOf(Dictionary<int, List<string>> messages, int statement) =>
        messages.TryGetValue(statement, out var list) ? [.. list.Select(m => m[..m.IndexOf(':')])] : [];

    /// <summary>The forms whose statement is one of <paramref name="edition"/>'s: a form that writes a later format is a syntax error there.</summary>
    private static List<string> FormsAt(int edition) => [.. Forms.Where(f => StatementOf(f, edition) is not null
        && (edition != 85 || !Later.IsMatch(f))
        && (edition >= 2014 || !f.Contains("FPT", StringComparison.Ordinal))
        && (edition >= 2023 || !f.Contains("MT", StringComparison.Ordinal)))];

    private static CobolParserCore.StatementContext? StatementOf(string form, int edition)
    {
        string text = form.Replace('@', 'P');
        var statement = FragmentParse.Parse(text, EditionInfo.Of(edition), TokenRetypes.None, prime: null, rewriteZero: true, parser =>
        {
            // What the procedure division's rule does before its statements. It knows the screen-names of the data division, which is not here: SCN is the forms' one.
            if (!form.Contains("SCN", StringComparison.Ordinal)) PositionedStatementReading.Mark(parser);
            return parser.statement();
        });
        return statement is not null && statement.Stop.StopIndex == text.Length - 1 ? statement : null;
    }

    public static TheoryData<int, string> RefusedAt()
    {
        var rows = new TheoryData<int, string>();
        foreach (string description in Refused)
            foreach (int edition in (int[])[85, 2002, 2014, 2023])
                if (edition != 85 || !(description.Contains("TYPE", StringComparison.Ordinal) || description.Contains("SAME", StringComparison.Ordinal)))
                    rows.Add(edition, description);
        return rows;
    }

    /// <summary>The forms that are wrong whatever P is, with the message of that mistake: an address-identifier is of class pointer, which no
    /// statement here takes (§2023:14.9.11.3 SR1 and SR3; §2023:14.9.25.3 SR1).</summary>
    private static readonly Dictionary<string, string> WrongByThemselves = new(StringComparer.Ordinal)
    {
        ["DISPLAY ADDRESS OF @"] = "COBOL1694",
        ["DISPLAY SCN AT LINE ADDRESS OF @"] = "COBOL9813",
        ["MOVE ADDRESS OF @ TO AN"] = "COBOL0809",
    };

    /// <summary>The codes a form draws whatever conforming description its item has.</summary>
    private static readonly Dictionary<int, Lazy<HashSet<string>[]>> DrawnWhateverTheDescription = new[] { 85, 2002, 2014, 2023 }.ToDictionary(
        edition => edition, edition => new Lazy<HashSet<string>[]>(() =>
        {
            var forms = FormsAt(edition);
            var statements = forms.ConvertAll(f => f.Replace('@', 'P'));
            // A description the edition does not have is no conforming one of it.
            var programs = Conforming.Where(d => edition != 85 || !Regex.IsMatch(d, "FLOAT|POINTER|OBJECT|PIC N|PIC 1"))
                .Select(d => MessagesOf(edition, d, statements)).ToList();
            return [.. forms.Select((form, i) =>
            {
                var drawn = CodesOf(programs[0], i);
                foreach (var messages in programs) drawn.IntersectWith(CodesOf(messages, i));
                if (WrongByThemselves.TryGetValue(form, out var own)) drawn.Add(own);
                return drawn;
            })];
        }));

    /// <summary>§2023:4.2.2, and the clause of each refused description: the entry's message is the only one its mistake gives, whatever statement
    /// names the item.</summary>
    [Theory]
    [MemberData(nameof(RefusedAt))]
    public void AStatementNamingARefusedItem_ReportsNothingAboutIt(int edition, string description)
    {
        var forms = FormsAt(edition);
        var messages = MessagesOf(edition, description, forms.ConvertAll(f => f.Replace('@', 'P')));
        var known = DrawnWhateverTheDescription[edition].Value;
        var false_ = new List<string>();
        for (int i = 0; i < forms.Count; i++)
            if (messages.TryGetValue(i, out var list))
                false_.AddRange(list.Where(m => !known[i].Contains(m[..m.IndexOf(':')])).Select(m => $"{forms[i]}\n    {m}"));
        Assert.True(false_.Count == 0, $"{false_.Count} message(s) about an item whose description ({description}) was refused, at {edition}:\n" + string.Join("\n", false_));
        Assert.Equal(1, messages.Where(e => e.Key < 0).Sum(e => e.Value.Count));   // the entry's own
    }

    private static readonly Regex Beside = new(@"(?<![\w-])(AN|A9|NA|NU|NV|NE|BO|PTR|PPT|OBR|OBC|IDA|GR|TI|TE1)(?![\w-])");

    /// <summary>§2023:8.4.2.1: a name beside the refused item that identifies nothing is a second mistake, and keeps its message. Every other operand of
    /// every form is misspelled in turn, and the program that misspells it beside a conforming item says which are reported.</summary>
    [Theory]
    [InlineData(2023, "01 P TYPE NOSUCH.")]
    [InlineData(2023, "01 P PIC 9V9V9.")]
    [InlineData(85, "01 P PIC 9V9V9.")]
    public void AnUndefinedNameBesideARefusedItem_KeepsItsReport(int edition, string description)
    {
        List<string> statements = [.. FormsAt(edition).SelectMany(f => Beside.Matches(f)
            .Select(m => (f[..m.Index] + "NOWHERE" + f[(m.Index + m.Length)..]).Replace('@', 'P'))).Distinct()];
        Assert.True(statements.Count > (edition == 85 ? 100 : 300), $"{statements.Count} statements");
        var refused = MessagesOf(edition, description, statements);
        var conforming = ((string[])["01 P PIC 9(3).", "01 P PIC X(3)."]).Select(d => MessagesOf(edition, d, statements)).ToList();
        static bool Names(Dictionary<int, List<string>> messages, int i) =>
            messages.TryGetValue(i, out var list) && list.Any(m => m.Contains("NOWHERE", StringComparison.Ordinal));
        var lost = statements.Where((_, i) => conforming.Any(c => Names(c, i)) && !Names(refused, i)).ToList();
        Assert.True(lost.Count == 0, $"{lost.Count} statement(s) lose the report of NOWHERE beside a refused item, at {edition}:\n" + string.Join("\n", lost));
    }

    /// <summary>§2023:14.9.39.2: SET selects its format from its operands, and a refused one selects none. A valid operand beside it is never the one
    /// blamed, and a wrong one is.</summary>
    [Theory]
    [InlineData("SET P TO PTR", "")]
    [InlineData("SET P TO OBR", "")]
    [InlineData("SET P PTR TO NULL", "")]
    [InlineData("SET P UP BY 1", "")]
    [InlineData("SET PTR TO P", "")]
    [InlineData("SET P TO NU + PTR", "COBOL0844")]   // §2023:8.8.1.1: a pointer is no operand of an arithmetic expression
    [InlineData("SET P TI TO PTR", "COBOL0869")]      // §2023:14.9.39.3 SR17: TI is no data-pointer
    [InlineData("SET P PTR TO NU", "COBOL0869")]      // SR17: NU is no data-pointer
    [InlineData("SET P OBR TO NU", "COBOL0867")]      // SR9: NU is no object reference
    public void ASet_BlamesNoValidOperandBesideARefusedOne(string statement, string codes)
    {
        foreach (string description in Refused)
        {
            var messages = MessagesOf(2023, description, [statement]);
            Assert.Equal(codes, string.Join(" ", messages.TryGetValue(0, out var list) ? list.Select(m => m[..m.IndexOf(':')]) : []));
        }
    }

    /// <summary>The operand positions no form can hold a refused item in, each with the reason.</summary>
    private static readonly Dictionary<string, string> NoPosition = new(StringComparer.Ordinal)
    {
        ["communicationSendStatement > sendingIdentifier"] = "SEND cd-name FROM and SEND TO data-name FROM are the same words, told apart by the program's "
            + "CD entries, which a statement parsed alone does not have; the form SEND CO FROM @ holds it at 85",
        ["statement > useStatement"] = UseReason,
        ["useStatement > useDebugTarget"] = UseReason,
        ["useDebugTarget > dataReference"] = UseReason,
    };

    private const string UseReason = "USE is written in the declaratives alone (§1985:XV.3.2.3 SR1), so it is no statement of a paragraph; "
        + "AUseForDebugging_NamesARefusedItem holds it";

    /// <summary>§1985:XV.3.2: USE FOR DEBUGGING names an identifier, and asks nothing about a refused one.</summary>
    [Fact]
    public void AUseForDebugging_NamesARefusedItem() =>
        Assert.StartsWith("COBOL1934", Assert.Single(EditionHarness.Compile("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SWEEPUSE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            SOURCE-COMPUTER. X WITH DEBUGGING MODE.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 P PIC 9V9V9.
            PROCEDURE DIVISION.
            DECLARATIVES.
            D1 SECTION. USE FOR DEBUGGING ON ALL REFERENCES OF P.
            D1P. CONTINUE.
            END DECLARATIVES.
            M SECTION.
            M0. STOP RUN.
            """, 85, format: InitialReferenceFormat.Free).Diagnostics).ToString().Split("error ")[1]);

    /// <summary>⛔ THE SWEEP'S COMPLETENESS, READ FROM THE GRAMMAR. An operand position is an edge of the grammar: a rule and the rule it calls, on a
    /// way from <c>statement</c> to <c>dataReference</c>. Each edge is on the way to the refused item of some form, or is listed in
    /// <see cref="NoPosition"/> with the reason. So a new statement, and a new operand of an old one, fails here until it has a form.</summary>
    [Fact]
    public void EveryOperandPositionOfEveryStatement_IsSwept()
    {
        var calls = CallsOfTheGrammar();
        var holds = new HashSet<Type> { typeof(CobolParserCore.DataReferenceContext) };
        while (calls.Where(c => !holds.Contains(c.Key) && c.Value.Overlaps(holds)).Select(c => c.Key).ToList() is { Count: > 0 } more) holds.UnionWith(more);
        var reached = new HashSet<Type> { typeof(CobolParserCore.StatementContext) };
        for (var open = new Queue<Type>(reached); open.TryDequeue(out var rule);)
            foreach (var called in calls[rule].Where(holds.Contains))
                if (called != typeof(CobolParserCore.DataReferenceContext) && reached.Add(called)) open.Enqueue(called);
        var required = reached.SelectMany(rule => calls[rule].Where(holds.Contains).Select(called => Edge(rule, called))).ToHashSet(StringComparer.Ordinal);

        var swept = new HashSet<string>(StringComparer.Ordinal);
        // Two readings, because the communication module's statements and a NOT before a relational operator are COBOL-85's alone.
        var readings = Forms.ToDictionary(form => form, form => ((int[])[85, 2023]).Select(edition => StatementOf(form, edition)).OfType<IParseTree>().ToList());
        var misspelled = Forms.Where(form => readings[form].Count == 0).ToList();
        Assert.True(misspelled.Count == 0, "these forms are no statement:\n" + string.Join("\n", misspelled));
        foreach (var tree in readings.Values.SelectMany(trees => trees)) Sweep(tree);
        void Sweep(IParseTree node)
        {
            if (node is CobolParserCore.DataReferenceContext reference && reference.GetText() == "P")
                for (RuleContext at = reference; at is not CobolParserCore.StatementContext; at = at.Parent)
                    swept.Add(Edge(RuleOf(at.Parent.GetType()), RuleOf(at.GetType())));
            for (int i = 0; i < node.ChildCount; i++) Sweep(node.GetChild(i));
        }

        var missing = required.Except(swept).Except(NoPosition.Keys).Order(StringComparer.Ordinal).ToList();
        Assert.True(missing.Count == 0, $"{missing.Count} of {required.Count} operand position(s) have no form in this sweep:\n" + string.Join("\n", missing));
        Assert.Empty(NoPosition.Keys.Except(required).Concat(NoPosition.Keys.Intersect(swept)));   // no entry outlives its reason
    }

    private static string Edge(Type rule, Type called) => $"{NameOf(rule)} > {NameOf(called)}";

    private static string NameOf(Type rule) => char.ToLowerInvariant(rule.Name[0]) + rule.Name[1..^"Context".Length];

    /// <summary>The rule of a context: a labelled alternative's context derives from its rule's.</summary>
    private static Type RuleOf(Type context)
    {
        while (context.BaseType is { } above && above != typeof(ParserRuleContext) && above.DeclaringType == typeof(CobolParserCore)) context = above;
        return context;
    }

    /// <summary>The rules each rule calls, as the generated contexts declare them. A statement inside a statement has forms of its own, so the calls of
    /// <c>statement</c> and <c>statementBlock</c> are not followed.</summary>
    private static Dictionary<Type, HashSet<Type>> CallsOfTheGrammar()
    {
        var calls = new Dictionary<Type, HashSet<Type>>();
        foreach (var context in typeof(CobolParserCore).GetNestedTypes(BindingFlags.Public | BindingFlags.NonPublic)
                     .Where(t => t.IsAssignableTo(typeof(ParserRuleContext))))
        {
            if (!calls.TryGetValue(RuleOf(context), out var called)) calls[RuleOf(context)] = called = [];
            foreach (var accessor in context.GetMethods(BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance | BindingFlags.DeclaredOnly))
            {
                var result = accessor.ReturnType.IsArray ? accessor.ReturnType.GetElementType()! : accessor.ReturnType;
                if (result.DeclaringType == typeof(CobolParserCore) && result.IsAssignableTo(typeof(ParserRuleContext))
                    && result != typeof(CobolParserCore.StatementContext) && result != typeof(CobolParserCore.StatementBlockContext))
                    called.Add(RuleOf(result));
            }
        }
        return calls;
    }
}
