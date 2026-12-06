// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Backend.Cil.Lowering;

// THE STATEMENTS NO FAMILY LOWERS YET (kb/Work PB6834): one arm per bound statement kind, each a refusal that names the
// statement's family (CilFamilies.Of). The visitor interface is generated from the closed BoundStatement hierarchy, so a
// statement kind the binder adds does not compile here until it has an arm: a refusal, or its lowering in
// StatementLowering.cs, which is where an arm moves when its family is lowered.
internal sealed partial class StatementLowering
{
    public bool Visit(BoundAccept n) => Refuse(n);
    public bool Visit(BoundActivationSite n) => Refuse(n);
    public bool Visit(BoundAddGiving n) => Refuse(n);
    public bool Visit(BoundAllocate n) => Refuse(n);
    public bool Visit(BoundAlter n) => Refuse(n);
    public bool Visit(BoundCallProgram n) => Refuse(n);
    public bool Visit(BoundCancel n) => Refuse(n);
    public bool Visit(BoundClose n) => Refuse(n);
    public bool Visit(BoundCommitRollback n) => Refuse(n);
    public bool Visit(BoundCommunicationStatement n) => Refuse(n);
    public bool Visit(BoundCompute n) => Refuse(n);
    public bool Visit(BoundComputeBoolean n) => Refuse(n);
    public bool Visit(BoundContinueAfter n) => Refuse(n);
    public bool Visit(BoundCorresponding n) => Refuse(n);
    public bool Visit(BoundDebugTriggered n) => Refuse(n);
    public bool Visit(BoundDeferredToExpansion n) => Refuse(n);
    public bool Visit(BoundDivideGiving n) => Refuse(n);
    public bool Visit(BoundDivideInto n) => Refuse(n);
    public bool Visit(BoundDivideRemainder n) => Refuse(n);
    public bool Visit(BoundEcChecked n) => Refuse(n);
    public bool Visit(BoundEvaluate n) => Refuse(n);
    public bool Visit(BoundExceptionPerform n) => Refuse(n);
    public bool Visit(BoundExitParagraph n) => Refuse(n);
    public bool Visit(BoundExitPerform n) => Refuse(n);
    public bool Visit(BoundExitProgram n) => Refuse(n);
    public bool Visit(BoundExitSection n) => Refuse(n);
    public bool Visit(BoundFree n) => Refuse(n);
    public bool Visit(BoundGenerate n) => Refuse(n);
    public bool Visit(BoundGoTo n) => Refuse(n);
    public bool Visit(BoundGoToAlterable n) => Refuse(n);
    public bool Visit(BoundGoToDepending n) => Refuse(n);
    public bool Visit(BoundHoldTableAll n) => Refuse(n);
    public bool Visit(BoundIf n) => Refuse(n);
    public bool Visit(BoundImplicitSeries n) => Refuse(n);
    public bool Visit(BoundInitialize n) => Refuse(n);
    public bool Visit(BoundInitiate n) => Refuse(n);
    public bool Visit(BoundInlinePerform n) => Refuse(n);
    public bool Visit(BoundInspect n) => Refuse(n);
    public bool Visit(BoundInvoke n) => Refuse(n);
    public bool Visit(BoundInvokeNull n) => Refuse(n);
    public bool Visit(BoundInvokeUniversal n) => Refuse(n);
    public bool Visit(BoundKeyedDelete n) => Refuse(n);
    public bool Visit(BoundKeyedDeleteFile n) => Refuse(n);
    public bool Visit(BoundKeyedRead n) => Refuse(n);
    public bool Visit(BoundKeyedRewrite n) => Refuse(n);
    public bool Visit(BoundKeyedStart n) => Refuse(n);
    public bool Visit(BoundKeyedWrite n) => Refuse(n);
    public bool Visit(BoundMerge n) => Refuse(n);
    public bool Visit(BoundMethodReturn n) => Refuse(n);
    public bool Visit(BoundMultiplyBy n) => Refuse(n);
    public bool Visit(BoundMultiplyGiving n) => Refuse(n);
    public bool Visit(BoundNextSentence n) => Refuse(n);
    public bool Visit(BoundNop n) => Refuse(n);
    public bool Visit(BoundObjectView n) => Refuse(n);
    public bool Visit(BoundOpen n) => Refuse(n);
    public bool Visit(BoundOutOfLinePerform n) => Refuse(n);
    public bool Visit(BoundPositionValue n) => Refuse(n);
    public bool Visit(BoundRaise n) => Refuse(n);
    public bool Visit(BoundRaiseObject n) => Refuse(n);
    public bool Visit(BoundRead n) => Refuse(n);
    public bool Visit(BoundReceiveMessage n) => Refuse(n);
    public bool Visit(BoundReceiverBrackets n) => Refuse(n);
    public bool Visit(BoundRejected n) => Refuse(n);
    public bool Visit(BoundRelease n) => Refuse(n);
    public bool Visit(BoundResume n) => Refuse(n);
    public bool Visit(BoundReturn n) => Refuse(n);
    public bool Visit(BoundRewrite n) => Refuse(n);
    public bool Visit(BoundSaveLocale n) => Refuse(n);
    public bool Visit(BoundSearch n) => Refuse(n);
    public bool Visit(BoundSelfReference n) => Refuse(n);
    public bool Visit(BoundSendResponse n) => Refuse(n);
    public bool Visit(BoundSendToServer n) => Refuse(n);
    public bool Visit(BoundSequence n) => Refuse(n);
    public bool Visit(BoundSetCapacity n) => Refuse(n);
    public bool Visit(BoundSetConditions n) => Refuse(n);
    public bool Visit(BoundSetContent n) => Refuse(n);
    public bool Visit(BoundSetEntry n) => Refuse(n);
    public bool Visit(BoundSetFunctionAddress n) => Refuse(n);
    public bool Visit(BoundSetFunctionPointer n) => Refuse(n);
    public bool Visit(BoundSetLastException n) => Refuse(n);
    public bool Visit(BoundSetLocale n) => Refuse(n);
    public bool Visit(BoundSetMessageTag n) => Refuse(n);
    public bool Visit(BoundSetObjectRef n) => Refuse(n);
    public bool Visit(BoundSetPointer n) => Refuse(n);
    public bool Visit(BoundSetPointerUpDown n) => Refuse(n);
    public bool Visit(BoundSetProgramPointer n) => Refuse(n);
    public bool Visit(BoundSetSize n) => Refuse(n);
    public bool Visit(BoundSetSwitches n) => Refuse(n);
    public bool Visit(BoundSetTo n) => Refuse(n);
    public bool Visit(BoundSetUpDown n) => Refuse(n);
    public bool Visit(BoundSort n) => Refuse(n);
    public bool Visit(BoundStopLiteral n) => Refuse(n);
    public bool Visit(BoundStringStmt n) => Refuse(n);
    public bool Visit(BoundSubtractFrom n) => Refuse(n);
    public bool Visit(BoundSubtractGiving n) => Refuse(n);
    public bool Visit(BoundSuppress n) => Refuse(n);
    public bool Visit(BoundTableSort n) => Refuse(n);
    public bool Visit(BoundTerminate n) => Refuse(n);
    public bool Visit(BoundUnlock n) => Refuse(n);
    public bool Visit(BoundUnstringStmt n) => Refuse(n);
    public bool Visit(BoundUnsupported n) => Refuse(n);
    public bool Visit(BoundValidate n) => Refuse(n);
    public bool Visit(BoundWrite n) => Refuse(n);
}
