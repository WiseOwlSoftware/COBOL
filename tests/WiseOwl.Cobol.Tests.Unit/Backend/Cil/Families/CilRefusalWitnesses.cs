// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Families;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Compiler.Binding.Model;
using static WiseOwl.Cobol.Lowering.Tree.EmitFamily;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// THE REFUSAL WITNESSES OF THE CIL LOWERING (kb/Work PB6834 P6): for every refusing shape string of
/// <c>CilLowering.Admit</c>, <c>ProgramLowering.Unlowered</c> and <c>StatementLowering</c>, a program that reaches it,
/// and for every family the lowering refuses whole, a program that uses it. Each states EVERY refusal the program draws,
/// in the order the lowering meets them (the admission's facts, then the data, then the statements in source order), so
/// a refusal that goes missing or appears is a failure. Each program is otherwise a valid COBOL program the C# back end
/// compiles (<c>CilRefusalTests</c> proves it), so the refusal is the back end's, never the source's.
/// </summary>
internal static class CilRefusalWitnesses
{
    /// <summary>A program named <paramref name="id"/> with the WORKING-STORAGE entries <paramref name="data"/> and the
    /// procedure <paramref name="procedure"/>, after <paramref name="environment"/> (the ENVIRONMENT DIVISION, or empty).</summary>
    private static string Program(string id, string data, string procedure, string environment = "") => CilWitnesses.Fixed($"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {id}.
        {environment}
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9(3) VALUE 1.
        {data}
        PROCEDURE DIVISION.
        MAIN-PARA.
        {procedure}
            STOP RUN.
        """);

    private static CilWitnessProgram R(string name, int edition, string source, string rule, params (EmitFamily, string?)[] refusals) =>
        new(name, edition, source, rule) { Refusals = refusals };

    private const string NotZoned = "an elementary item that is not numeric with usage DISPLAY";

    /// <summary>A program the external repository publishes, for a witness that names it.</summary>
    private static readonly string PublishedProgram = CilWitnesses.Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PUBPROG.
        PROCEDURE DIVISION.
        MAIN-PARA.
            GOBACK.
        """);

    /// <summary>A class the external repository publishes, for a witness that names it.</summary>
    private static readonly string PublishedClass = CilWitnesses.Fixed("""
        IDENTIFICATION DIVISION.
        CLASS-ID. PUBCLASS.
        END CLASS PUBCLASS.
        """);

    /// <summary>Every refusal witness.</summary>
    public static IReadOnlyList<CilWitnessProgram> All { get; } =
    [
        // ── StatementLowering: the shapes a lowered arm refuses ──────────────────────────────────────────────────────────
        R("rdispnumlit", 2023, Program("RDISPNUMLIT", "", "    DISPLAY 5."), "DISPLAY of a numeric literal",
            (Display, "an operand that is neither an alphanumeric literal nor an elementary numeric DISPLAY integer item")),
        R("rmoverecv", 2023, Program("RMOVERECV", "01 X PIC X.", "    MOVE 1 TO X."), "MOVE to an alphanumeric item",
            (AlphanumericData, $"{NotZoned} (X)"),
            (Move, "a receiving operand that is not an elementary numeric DISPLAY integer item")),
        R("rmovezero", 2023, Program("RMOVEZERO", "", "    MOVE ZERO TO N."), "MOVE of a figurative constant",
            (Move, "a sending operand that is neither an integer numeric literal nor an elementary numeric DISPLAY integer item")),
        R("rmoveall", 2023, Program("RMOVEALL", "", "    MOVE ALL \"1\" TO N."), "MOVE ALL literal",
            (Move, "a move that is not an elementary conversion (a group move, a figurative fill, an overlapping move)")),
        R("rmovegroup", 2023, Program("RMOVEGROUP", "01 G.\n    05 X PIC X.\n01 M PIC 9(3) VALUE 1.", "    MOVE G TO M."), "MOVE of a group to a numeric item",
            (GroupRecords, "a group item (G)"),
            (ZonedIntegerData, "a numeric item held as its character image (M)"),
            (Move, "a receiving operand that is not an elementary numeric DISPLAY integer item")),
        R("rmovesend", 2023, Program("RMOVESEND", "", "    MOVE 1.5 TO N."), "MOVE of a literal with a fraction",
            (Move, "a sending operand that is neither an integer numeric literal nor an elementary numeric DISPLAY integer item")),
        R("rmovesendval", 2023, Program("RMOVESENDVAL", "01 A PIC 9(3) VALUE 5.\n01 B PIC 9(3) VALUE 1.\n01 C PIC 9(3) VALUE 1.",
            "    MOVE A TO B C."), "MOVE of an item to several receivers (the binder stores the sender once, before the moves)",
            // The sending value's temporary is a data description of no section, at no level 01 or 77; the activation
            // site is refused under the family of the statement written, the last step of the sequence it wraps.
            (ParametersAndLinkage, "a data description outside the WORKING-STORAGE section"),
            (GroupRecords, "an item that is not a level 01 or 77 WORKING-STORAGE entry (__SENDVAL-4)"),
            (Move, "a statement with an operand evaluated before it (a sending item moved to several receivers, a function or inline invocation)")),
        R("raddsize", 2023, Program("RADDSIZE", "", "    ADD 1 TO N ON SIZE ERROR DISPLAY \"E\" END-ADD."), "ADD ON SIZE ERROR",
            (Arithmetic, "an ON SIZE ERROR or NOT ON SIZE ERROR phrase")),
        R("radd85", 85, Program("RADD85", "", "    ADD 1 TO N."), "ADD under COBOL-85",
            (Arithmetic, "an arithmetic statement under an edition whose unphrased size error is not fatal")),
        R("raddfrac", 2023, Program("RADDFRAC", "", "    ADD 1.5 TO N."), "ADD of a literal with a fraction",
            (Arithmetic, "an operand that is neither an integer literal nor an elementary numeric DISPLAY integer item of at most 18 digits")),
        R("raddwideop", 2023, Program("RADDWIDEOP", "01 W PIC 9(20) VALUE 1.", "    ADD W TO N."), "ADD of a 20-digit operand",
            (Arithmetic, "an operand that is neither an integer literal nor an elementary numeric DISPLAY integer item of at most 18 digits")),
        R("raddwiderecv", 2023, Program("RADDWIDERECV", "01 W PIC 9(20) VALUE 1.", "    ADD 1 TO W."), "ADD to a 20-digit receiver",
            (Arithmetic, "a receiving operand that is not an elementary numeric DISPLAY integer item of at most 18 digits")),
        R("rstopstatus", 2023, Program("RSTOPSTATUS", "", "    STOP RUN WITH NORMAL STATUS."), "STOP RUN WITH NORMAL STATUS",
            (Termination, "a WITH STATUS phrase")),
        R("rgobackstatus", 2023, Program("RGOBACKSTATUS", "", "    GOBACK WITH NORMAL STATUS."), "GOBACK WITH NORMAL STATUS",
            (Termination, "a RETURNING, RAISING or WITH STATUS phrase")),

        // ── StatementLowering.Refused: a family not lowered, or a statement of a partial family with no arm yet ────────────
        R("raccept", 2023, Program("RACCEPT", "", "    ACCEPT N."), "ACCEPT", (Accept, null)),
        R("rsubtract", 2023, Program("RSUBTRACT", "", "    SUBTRACT 1 FROM N."), "SUBTRACT", (Arithmetic, null)),
        R("rexitprogram", 2023, Program("REXITPROGRAM", "", "    EXIT PROGRAM."), "EXIT PROGRAM", (Termination, null)),
        R("rif", 2023, Program("RIF", "", "    IF N = 1 DISPLAY \"x\" END-IF."), "IF", (IfAndEvaluate, null)),
        R("rperform", 2023, Program("RPERFORM", "", "    PERFORM 2 TIMES\n        DISPLAY \"x\"\n    END-PERFORM."), "an inline PERFORM", (PerformAndGoTo, null)),
        R("ralter", 85, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RALTER.
            PROCEDURE DIVISION.
            MAIN-PARA.
                ALTER P1 TO PROCEED TO P3.
                GO TO P1.
            P1.
                GO TO P2.
            P2.
                STOP RUN.
            P3.
                STOP RUN.
            """), "ALTER and the GO TO it alters", (AlterAndGoToDepending, null), (PerformAndGoTo, null)),
        R("rinitialize", 2023, Program("RINITIALIZE", "", "    INITIALIZE N."), "INITIALIZE", (InitializeAndValidate, null)),
        R("rcall", 2023, Program("RCALL", "", "    CALL \"SUBPROG\"."), "CALL", (InterProgramCommunication, null)),
        R("rset", 2023, Program("RSET", "", "    SET SW1 TO ON.",
            "ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nSPECIAL-NAMES.\n    SWITCH-1 IS SW1 ON STATUS IS SW1-ON."),
            "SET of a switch", (Set, null)),
        R("rinspect", 2023, Program("RINSPECT", "01 K PIC 9(3) VALUE 0.", "    INSPECT N TALLYING K FOR ALL \"1\"."), "INSPECT",
            (StringHandling, null)),
        R("rpointer", 2023, Program("RPOINTER", "01 P USAGE POINTER.", "    SET P TO NULL."), "SET of a pointer",
            (PointersAndAllocation, $"{NotZoned} (P)"), (PointersAndAllocation, null)),
        R("rraise", 2023, Program("RRAISE", "", "    RAISE EXCEPTION EC-SIZE-OVERFLOW."), "RAISE (its exception machinery is refused at admission, before any statement)", (ExceptionMachinery, null)),
        R("rlocale", 2023, Program("RLOCALE", "", "    SET LOCALE LC_ALL TO USER-DEFAULT."), "SET LOCALE", (Locale, null)),
        R("rinvoke", 2023, Program("RINVOKE", "01 O USAGE OBJECT REFERENCE.", "    INVOKE O \"Run\"."), "INVOKE",
            (ObjectOrientedStatements, $"{NotZoned} (O)"), (ObjectOrientedStatements, null)),
        R("rcommit", 2023, Program("RCOMMIT", "", "    COMMIT."), "COMMIT", (MessagingAndTransactions, null)),
        R("rmovecorr", 2023, Program("RMOVECORR", "01 G1.\n    05 A PIC 9.\n01 G2.\n    05 A PIC 9.", "    MOVE CORRESPONDING G1 TO G2."),
            "MOVE CORRESPONDING", (GroupRecords, "a group item (G1)"), (GroupRecords, "a group item (G2)"), (Move, null)),

        // ── ProgramLowering.Unlowered: the data ─────────────────────────────────────────────────────────────────────────
        R("rgroup", 2023, Program("RGROUP", "01 G.\n    05 A PIC 9.", ""), "a group item", (GroupRecords, "a group item (G)")),
        R("ralnum", 2023, Program("RALNUM", "01 X PIC X(3).", ""), "an alphanumeric item", (AlphanumericData, $"{NotZoned} (X)")),
        R("rfraction", 2023, Program("RFRACTION", "01 F PIC 9V9.", ""), "a fraction",
            (ZonedIntegerData, "a numeric item with a fraction or a scaling position (F)")),
        R("rredefines", 2023, Program("RREDEFINES", "01 A PIC 9.\n01 B REDEFINES A PIC 9.", ""), "REDEFINES",
            (GroupRecords, "an item that redefines, is redefined or is renamed (A)"),
            (GroupRecords, "an item that redefines, is redefined or is renamed (B)")),
        R("rlevel88", 2023, Program("RLEVEL88", "01 A PIC 9.\n    88 A-ON VALUE 1.", ""), "a condition-name",
            (ConditionNames, "an item with condition-names (A)")),
        R("rglobal", 2023, Program("RGLOBAL", "01 A PIC 9 GLOBAL.", ""), "GLOBAL",
            (ExternalAndGlobalData, "an EXTERNAL, GLOBAL, BASED, CONSTANT RECORD, PROPERTY, ANY LENGTH or DYNAMIC LENGTH item (A)")),
        R("rsameas", 2023, Program("RSAMEAS", "01 B SAME AS N.", ""), "SAME AS",
            (GroupRecords, "a TYPEDEF, TYPE or SAME AS item (B)")),
        R("rsync", 2023, Program("RSYNC", "01 A PIC 9 SYNCHRONIZED.", ""), "SYNCHRONIZED",
            (ZonedIntegerData, "a BLANK WHEN ZERO, JUSTIFIED, SYNCHRONIZED, ALIGNED or SELECT WHEN item (A)")),
        R("rvaluezero", 2023, Program("RVALUEZERO", "01 A PIC 9 VALUE ZERO.", ""), "VALUE ZERO",
            (ZonedIntegerData, "a VALUE that is not an integer literal (A)")),

        // ── CilLowering.Admit: the compilation and the unit ─────────────────────────────────────────────────────────────
        R("rturn", 2023, CilWitnesses.Fixed(">>TURN EC-ALL CHECKING ON") + Program("RTURN", "", ""), "TURN checking on", (ExceptionMachinery, null)),
        R("rfiles", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RFILES.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT F ASSIGN TO "f.dat".
            DATA DIVISION.
            FILE SECTION.
            FD F.
            01 FR PIC X(10).
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "a file", (FilesAndDeclaratives, null)),
        R("rfunction", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            FUNCTION-ID. RFUNCTION.
            DATA DIVISION.
            LINKAGE SECTION.
            01 R PIC 9.
            PROCEDURE DIVISION RETURNING R.
            MAIN-PARA.
                MOVE 1 TO R.
                GOBACK.
            END FUNCTION RFUNCTION.
            """), "a FUNCTION-ID", (FunctionsAndPrototypes, null), (ContainedAndAttributedPrograms, null)),
        R("rnested", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RNESTED.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. INNER.
            PROCEDURE DIVISION.
            INNER-PARA.
                GOBACK.
            END PROGRAM INNER.
            END PROGRAM RNESTED.
            """), "a contained program", (ContainedAndAttributedPrograms, null),
            (ProgramShell, "a compilation group of more than one program")),
        R("rinitial", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RINITIAL IS INITIAL.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "an INITIAL program", (ContainedAndAttributedPrograms, null)),
        R("rtwo", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RTWO.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            END PROGRAM RTWO.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RTWOB.
            PROCEDURE DIVISION.
            MAIN-PARA.
                GOBACK.
            END PROGRAM RTWOB.
            """), "two programs", (ProgramShell, "a compilation group of more than one program")),
        R("rlinkage", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RLINKAGE.
            DATA DIVISION.
            LINKAGE SECTION.
            01 P PIC 9.
            PROCEDURE DIVISION USING P.
            MAIN-PARA.
                GOBACK.
            """), "a parameter", (ParametersAndLinkage, null)),
        R("rlocal", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RLOCAL.
            DATA DIVISION.
            LOCAL-STORAGE SECTION.
            01 L PIC 9.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "LOCAL-STORAGE", (ParametersAndLinkage, null)),
        R("rtypedef", 2023, Program("RTYPEDEF", "01 T TYPEDEF PIC 9.", ""), "a TYPEDEF", (ExternalAndGlobalData, null)),
        R("rexternal", 2023, Program("REXTERNAL", "01 A PIC 9 EXTERNAL.", ""), "an EXTERNAL item's backing",
            (ParametersAndLinkage, null)),
        R("rreport", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RREPORT.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT F ASSIGN TO "r.txt".
            DATA DIVISION.
            FILE SECTION.
            FD F REPORT IS RPT.
            REPORT SECTION.
            RD RPT PAGE LIMIT 66.
            01 TYPE DETAIL LINE 1.
                05 COLUMN 1 PIC X(2) VALUE "HI".
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "a REPORT SECTION, whose file the compilation's admission refuses first; the unit's facts are still read",
            (FilesAndDeclaratives, null), (ReportScreenCommunicationSections, null)),
        R("rcommunication", 85, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RCOMMUNICATION.
            DATA DIVISION.
            COMMUNICATION SECTION.
            CD CI FOR INPUT.
            01 CREC PIC X(87).
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "a COMMUNICATION SECTION", (ReportScreenCommunicationSections, null)),
        R("rdebug", 85, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RDEBUG.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            SOURCE-COMPUTER. X WITH DEBUGGING MODE.
            PROCEDURE DIVISION.
            DECLARATIVES.
            D SECTION.
                USE FOR DEBUGGING ON MAIN-PARA.
            END DECLARATIVES.
            S SECTION.
            MAIN-PARA.
                STOP RUN.
            """), "USE FOR DEBUGGING", (Debugging, null)),
        R("rsegment", 85, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RSEGMENT.
            PROCEDURE DIVISION.
            S1 SECTION 60.
            MAIN-PARA.
                STOP RUN.
            """), "an independent segment", (PerformAndGoTo, "independent segments")),
        R("roptions", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. ROPTIONS.
            OPTIONS.
                ARITHMETIC IS STANDARD-DECIMAL.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "an OPTIONS paragraph", (ProgramShell, "an OPTIONS paragraph")),
        R("rcollating", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RCOLLATING.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS ALPHA.
            SPECIAL-NAMES.
                ALPHABET ALPHA IS EBCDIC.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "a PROGRAM COLLATING SEQUENCE", (ProgramShell, "an OBJECT-COMPUTER classification or collating sequence")),
        R("rclass", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            CLASS-ID. RCLASS.
            END CLASS RCLASS.
            """), "a CLASS-ID", (ObjectOrientedUnits, null), (ProgramShell, "a compilation group that defines no program")),
        R("rprogspec", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RPROGSPEC.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                PROGRAM PUBPROG.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "a program specifier naming a program of the external repository",
            (InterProgramCommunication, "program specifiers")) with { Repository = PublishedProgram },
        R("rrepoclass", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RREPOCLASS.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS PUBCLASS.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 O USAGE OBJECT REFERENCE PUBCLASS.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "a class of the external repository", (Repository, null)) with { Repository = PublishedClass },
        R("rdigits", 2023, Program("RDIGITS", "", ""), "--numeric-display digits",
            (Display, "the digit-image form of a numeric item (--numeric-display digits)")) with { NumericDisplay = NumericDisplayForm.Digits },
    ];
}
