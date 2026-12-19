# treesitter/lib/include/tree_sitter/api.h --> treesitter/api.nim
import os, strutils
# import std/time_t  # To use C "time_t" uncomment this line and use time_t.Time

const buildOS {.magic: "BuildOS".}: string = hostOS
const sourcePath = when buildOS == "windows":
    currentSourcePath().replace('\\', '/').splitPath.head
  else:
    currentSourcePath().splitPath.head
{.passC: "-I\"" & sourcePath & "/lib/include\"".}
{.passC: "-I\"" & sourcePath & "/lib/include/tree_sitter\"".}
{.passC: "-I\"" & sourcePath & "/lib/src\"".}
{.passC: "-I\"" & sourcePath & "/utf8proc\"".}
const headerApi = sourcePath & "/lib/include/tree_sitter/api.h"
{.passC: "-DUTF8PROC_STATIC".}

when defined(treesitterFeatureWasm):
  const treesitterWasmtimeIncludePath* {.strdefine.} = "lib/include"
  import wasmtime
  const treesitterWasmtimeIncludePathAbsolute = static:
    if treesitterWasmtimeIncludePath.isAbsolute:
      treesitterWasmtimeIncludePath
    else:
      wasmDir / treesitterWasmtimeIncludePath
  {.compile("treesitter/lib/src/lib.c", "-DTREE_SITTER_FEATURE_WASM -I" & treesitterWasmtimeIncludePathAbsolute).}
else:
  {.compile: "treesitter/lib/src/lib.c".}

const
  TREE_SITTER_LANGUAGE_VERSION* = 15
  TREE_SITTER_MIN_COMPATIBLE_LANGUAGE_VERSION* = 13

type
  TSStateId* {.importc: "TSStateId", header: headerApi.} = uint16
  TSSymbol* {.importc: "TSSymbol", header: headerApi.} = uint16
  TSFieldId* {.importc: "TSFieldId", header: headerApi.} = uint16
  TSLanguage* {.importc: "TSLanguage", incompleteStruct, pure, header: headerApi.} = object
  TSParser* {.importc: "TSParser", incompleteStruct, pure, header: headerApi.} = object
  TSTree* {.importc: "TSTree", incompleteStruct, pure, header: headerApi.} = object
  TSQuery* {.importc: "TSQuery", incompleteStruct, pure, header: headerApi.} = object
  TSQueryCursor* {.importc: "TSQueryCursor", incompleteStruct, pure, header: headerApi.} = object
  TSLookaheadIterator* {.importc: "TSLookaheadIterator", incompleteStruct, pure, header: headerApi.} = object
  DecodeFunction* = proc (string: ptr uint8; length: uint32; codePoint: ptr int32): uint32 {.
      stdcall.}
  TSInputEncoding* {.importc: "TSInputEncoding", header: headerApi, size: sizeof(cint).} = enum
    TSInputEncodingUTF8, TSInputEncodingUTF16LE, TSInputEncodingUTF16BE,
    TSInputEncodingCustom
  TSSymbolType* {.importc: "TSSymbolType", header: headerApi, size: sizeof(cint).} = enum
    TSSymbolTypeRegular, TSSymbolTypeAnonymous, TSSymbolTypeSupertype,
    TSSymbolTypeAuxiliary
  TSPoint* {.importc: "TSPoint", header: headerApi, bycopy.} = object
    row* {.importc: "row".}: uint32
    column* {.importc: "column".}: uint32

  TSRange* {.importc: "TSRange", header: headerApi, bycopy.} = object
    startPoint* {.importc: "start_point".}: TSPoint
    endPoint* {.importc: "end_point".}: TSPoint
    startByte* {.importc: "start_byte".}: uint32
    endByte* {.importc: "end_byte".}: uint32

  TSInput* {.importc: "TSInput", header: headerApi, bycopy.} = object
    payload* {.importc: "payload".}: pointer
    read* {.importc: "read".}: proc (payload: pointer; byteIndex: uint32;
                                 position: TSPoint; bytesRead: ptr uint32): cstring {.
        stdcall.}
    encoding* {.importc: "encoding".}: TSInputEncoding
    decode* {.importc: "decode".}: DecodeFunction

  TSParseState* {.importc: "TSParseState", header: headerApi, bycopy.} = object
    payload* {.importc: "payload".}: pointer
    currentByteOffset* {.importc: "current_byte_offset".}: uint32
    hasError* {.importc: "has_error".}: bool

  TSParseOptions* {.importc: "TSParseOptions", header: headerApi, bycopy.} = object
    payload* {.importc: "payload".}: pointer
    progressCallback* {.importc: "progress_callback".}: proc (
        state: ptr TSParseState): bool {.stdcall.}

  TSLogType* {.importc: "TSLogType", header: headerApi, size: sizeof(cint).} = enum
    TSLogTypeParse, TSLogTypeLex
  TSLogger* {.importc: "TSLogger", header: headerApi, bycopy.} = object
    payload* {.importc: "payload".}: pointer
    log* {.importc: "log".}: proc (payload: pointer; logType: TSLogType; buffer: cstring) {.
        stdcall.}

  TSInputEdit* {.importc: "TSInputEdit", header: headerApi, bycopy.} = object
    startByte* {.importc: "start_byte".}: uint32
    oldEndByte* {.importc: "old_end_byte".}: uint32
    newEndByte* {.importc: "new_end_byte".}: uint32
    startPoint* {.importc: "start_point".}: TSPoint
    oldEndPoint* {.importc: "old_end_point".}: TSPoint
    newEndPoint* {.importc: "new_end_point".}: TSPoint

  TSNode* {.importc: "TSNode", header: headerApi, bycopy.} = object
    context* {.importc: "context".}: array[4, uint32]
    id* {.importc: "id".}: pointer
    tree* {.importc: "tree".}: ptr TSTree

  TSTreeCursor* {.importc: "TSTreeCursor", header: headerApi, bycopy.} = object
    tree* {.importc: "tree".}: pointer
    id* {.importc: "id".}: pointer
    context* {.importc: "context".}: array[3, uint32]

  TSQueryCapture* {.importc: "TSQueryCapture", header: headerApi, bycopy.} = object
    node* {.importc: "node".}: TSNode
    index* {.importc: "index".}: uint32

  TSQuantifier* {.importc: "TSQuantifier", header: headerApi, size: sizeof(cint).} = enum
    TSQuantifierZero = 0, TSQuantifierZeroOrOne, TSQuantifierZeroOrMore,
    TSQuantifierOne, TSQuantifierOneOrMore
  TSQueryMatch* {.importc: "TSQueryMatch", header: headerApi, bycopy.} = object
    id* {.importc: "id".}: uint32
    patternIndex* {.importc: "pattern_index".}: uint16
    captureCount* {.importc: "capture_count".}: uint16
    captures* {.importc: "captures".}: ptr TSQueryCapture

  TSQueryPredicateStepType* {.importc: "TSQueryPredicateStepType", header: headerApi, size: sizeof(cint).} = enum
    TSQueryPredicateStepTypeDone, TSQueryPredicateStepTypeCapture,
    TSQueryPredicateStepTypeString
  TSQueryPredicateStep* {.importc: "TSQueryPredicateStep", header: headerApi, bycopy.} = object
    `type`* {.importc: "type".}: TSQueryPredicateStepType
    valueId* {.importc: "value_id".}: uint32

  TSQueryError* {.importc: "TSQueryError", header: headerApi, size: sizeof(cint).} = enum
    TSQueryErrorNone = 0, TSQueryErrorSyntax, TSQueryErrorNodeType,
    TSQueryErrorField, TSQueryErrorCapture, TSQueryErrorStructure,
    TSQueryErrorLanguage
  TSQueryCursorState* {.importc: "TSQueryCursorState", header: headerApi, bycopy.} = object
    payload* {.importc: "payload".}: pointer
    currentByteOffset* {.importc: "current_byte_offset".}: uint32

  TSQueryCursorOptions* {.importc: "TSQueryCursorOptions", header: headerApi, bycopy.} = object
    payload* {.importc: "payload".}: pointer
    progressCallback* {.importc: "progress_callback".}: proc (
        state: ptr TSQueryCursorState): bool {.stdcall.}

  TSLanguageMetadata* {.importc: "TSLanguageMetadata", header: headerApi, bycopy.} = object
    majorVersion* {.importc: "major_version".}: uint8
    minorVersion* {.importc: "minor_version".}: uint8
    patchVersion* {.importc: "patch_version".}: uint8








proc tsParserNew*(): ptr TSParser {.stdcall, importc: "ts_parser_new",
                                header: headerApi.}
proc tsParserDelete*(self: ptr TSParser) {.stdcall, importc: "ts_parser_delete",
                                       header: headerApi.}
proc tsParserLanguage*(self: ptr TSParser): ptr TSLanguage {.stdcall,
    importc: "ts_parser_language", header: headerApi.}
proc tsParserSetLanguage*(self: ptr TSParser; language: ptr TSLanguage): bool {.stdcall,
    importc: "ts_parser_set_language", header: headerApi.}
proc tsParserSetIncludedRanges*(self: ptr TSParser; ranges: ptr TSRange; count: uint32): bool {.
    stdcall, importc: "ts_parser_set_included_ranges", header: headerApi.}
proc tsParserIncludedRanges*(self: ptr TSParser; count: ptr uint32): ptr TSRange {.
    stdcall, importc: "ts_parser_included_ranges", header: headerApi.}
proc tsParserParse*(self: ptr TSParser; oldTree: ptr TSTree; input: TSInput): ptr TSTree {.
    stdcall, importc: "ts_parser_parse", header: headerApi.}
proc tsParserParseWithOptions*(self: ptr TSParser; oldTree: ptr TSTree; input: TSInput;
                              parseOptions: TSParseOptions): ptr TSTree {.stdcall,
    importc: "ts_parser_parse_with_options", header: headerApi.}
proc tsParserParseString*(self: ptr TSParser; oldTree: ptr TSTree; string: cstring;
                         length: uint32): ptr TSTree {.stdcall,
    importc: "ts_parser_parse_string", header: headerApi.}
proc tsParserParseStringEncoding*(self: ptr TSParser; oldTree: ptr TSTree;
                                 string: cstring; length: uint32;
                                 encoding: TSInputEncoding): ptr TSTree {.stdcall,
    importc: "ts_parser_parse_string_encoding", header: headerApi.}
proc tsParserReset*(self: ptr TSParser) {.stdcall, importc: "ts_parser_reset",
                                      header: headerApi.}
proc tsParserSetTimeoutMicros*(self: ptr TSParser; timeoutMicros: uint64) {.stdcall,
    importc: "ts_parser_set_timeout_micros", header: headerApi.}
proc tsParserTimeoutMicros*(self: ptr TSParser): uint64 {.stdcall,
    importc: "ts_parser_timeout_micros", header: headerApi.}
proc tsParserSetCancellationFlag*(self: ptr TSParser; flag: ptr csize_t) {.stdcall,
    importc: "ts_parser_set_cancellation_flag", header: headerApi.}
proc tsParserCancellationFlag*(self: ptr TSParser): ptr csize_t {.stdcall,
    importc: "ts_parser_cancellation_flag", header: headerApi.}
proc tsParserSetLogger*(self: ptr TSParser; logger: TSLogger) {.stdcall,
    importc: "ts_parser_set_logger", header: headerApi.}
proc tsParserLogger*(self: ptr TSParser): TSLogger {.stdcall,
    importc: "ts_parser_logger", header: headerApi.}
proc tsParserPrintDotGraphs*(self: ptr TSParser; fd: cint) {.stdcall,
    importc: "ts_parser_print_dot_graphs", header: headerApi.}
proc tsTreeCopy*(self: ptr TSTree): ptr TSTree {.stdcall, importc: "ts_tree_copy",
    header: headerApi.}
proc tsTreeDelete*(self: ptr TSTree) {.stdcall, importc: "ts_tree_delete",
                                   header: headerApi.}
proc tsTreeRootNode*(self: ptr TSTree): TSNode {.stdcall,
    importc: "ts_tree_root_node", header: headerApi.}
proc tsTreeRootNodeWithOffset*(self: ptr TSTree; offsetBytes: uint32;
                              offsetExtent: TSPoint): TSNode {.stdcall,
    importc: "ts_tree_root_node_with_offset", header: headerApi.}
proc tsTreeLanguage*(self: ptr TSTree): ptr TSLanguage {.stdcall,
    importc: "ts_tree_language", header: headerApi.}
proc tsTreeIncludedRanges*(self: ptr TSTree; length: ptr uint32): ptr TSRange {.stdcall,
    importc: "ts_tree_included_ranges", header: headerApi.}
proc tsTreeEdit*(self: ptr TSTree; edit: ptr TSInputEdit) {.stdcall,
    importc: "ts_tree_edit", header: headerApi.}
proc tsTreeGetChangedRanges*(oldTree: ptr TSTree; newTree: ptr TSTree;
                            length: ptr uint32): ptr TSRange {.stdcall,
    importc: "ts_tree_get_changed_ranges", header: headerApi.}
proc tsTreePrintDotGraph*(self: ptr TSTree; fileDescriptor: cint) {.stdcall,
    importc: "ts_tree_print_dot_graph", header: headerApi.}
proc tsNodeType*(self: TSNode): cstring {.stdcall, importc: "ts_node_type",
                                      header: headerApi.}
proc tsNodeSymbol*(self: TSNode): TSSymbol {.stdcall, importc: "ts_node_symbol",
    header: headerApi.}
proc tsNodeLanguage*(self: TSNode): ptr TSLanguage {.stdcall,
    importc: "ts_node_language", header: headerApi.}
proc tsNodeGrammarType*(self: TSNode): cstring {.stdcall,
    importc: "ts_node_grammar_type", header: headerApi.}
proc tsNodeGrammarSymbol*(self: TSNode): TSSymbol {.stdcall,
    importc: "ts_node_grammar_symbol", header: headerApi.}
proc tsNodeStartByte*(self: TSNode): uint32 {.stdcall,
    importc: "ts_node_start_byte", header: headerApi.}
proc tsNodeStartPoint*(self: TSNode): TSPoint {.stdcall,
    importc: "ts_node_start_point", header: headerApi.}
proc tsNodeEndByte*(self: TSNode): uint32 {.stdcall, importc: "ts_node_end_byte",
    header: headerApi.}
proc tsNodeEndPoint*(self: TSNode): TSPoint {.stdcall, importc: "ts_node_end_point",
    header: headerApi.}
proc tsNodeString*(self: TSNode): cstring {.stdcall, importc: "ts_node_string",
                                        header: headerApi.}
proc tsNodeIsNull*(self: TSNode): bool {.stdcall, importc: "ts_node_is_null",
                                     header: headerApi.}
proc tsNodeIsNamed*(self: TSNode): bool {.stdcall, importc: "ts_node_is_named",
                                      header: headerApi.}
proc tsNodeIsMissing*(self: TSNode): bool {.stdcall, importc: "ts_node_is_missing",
                                        header: headerApi.}
proc tsNodeIsExtra*(self: TSNode): bool {.stdcall, importc: "ts_node_is_extra",
                                      header: headerApi.}
proc tsNodeHasChanges*(self: TSNode): bool {.stdcall, importc: "ts_node_has_changes",
    header: headerApi.}
proc tsNodeHasError*(self: TSNode): bool {.stdcall, importc: "ts_node_has_error",
                                       header: headerApi.}
proc tsNodeIsError*(self: TSNode): bool {.stdcall, importc: "ts_node_is_error",
                                      header: headerApi.}
proc tsNodeParseState*(self: TSNode): TSStateId {.stdcall,
    importc: "ts_node_parse_state", header: headerApi.}
proc tsNodeNextParseState*(self: TSNode): TSStateId {.stdcall,
    importc: "ts_node_next_parse_state", header: headerApi.}
proc tsNodeParent*(self: TSNode): TSNode {.stdcall, importc: "ts_node_parent",
                                       header: headerApi.}
proc tsNodeChildWithDescendant*(self: TSNode; descendant: TSNode): TSNode {.stdcall,
    importc: "ts_node_child_with_descendant", header: headerApi.}
proc tsNodeChild*(self: TSNode; childIndex: uint32): TSNode {.stdcall,
    importc: "ts_node_child", header: headerApi.}
proc tsNodeFieldNameForChild*(self: TSNode; childIndex: uint32): cstring {.stdcall,
    importc: "ts_node_field_name_for_child", header: headerApi.}
proc tsNodeFieldNameForNamedChild*(self: TSNode; namedChildIndex: uint32): cstring {.
    stdcall, importc: "ts_node_field_name_for_named_child", header: headerApi.}
proc tsNodeChildCount*(self: TSNode): uint32 {.stdcall,
    importc: "ts_node_child_count", header: headerApi.}
proc tsNodeNamedChild*(self: TSNode; childIndex: uint32): TSNode {.stdcall,
    importc: "ts_node_named_child", header: headerApi.}
proc tsNodeNamedChildCount*(self: TSNode): uint32 {.stdcall,
    importc: "ts_node_named_child_count", header: headerApi.}
proc tsNodeChildByFieldName*(self: TSNode; name: cstring; nameLength: uint32): TSNode {.
    stdcall, importc: "ts_node_child_by_field_name", header: headerApi.}
proc tsNodeChildByFieldId*(self: TSNode; fieldId: TSFieldId): TSNode {.stdcall,
    importc: "ts_node_child_by_field_id", header: headerApi.}
proc tsNodeNextSibling*(self: TSNode): TSNode {.stdcall,
    importc: "ts_node_next_sibling", header: headerApi.}
proc tsNodePrevSibling*(self: TSNode): TSNode {.stdcall,
    importc: "ts_node_prev_sibling", header: headerApi.}
proc tsNodeNextNamedSibling*(self: TSNode): TSNode {.stdcall,
    importc: "ts_node_next_named_sibling", header: headerApi.}
proc tsNodePrevNamedSibling*(self: TSNode): TSNode {.stdcall,
    importc: "ts_node_prev_named_sibling", header: headerApi.}
proc tsNodeFirstChildForByte*(self: TSNode; byte: uint32): TSNode {.stdcall,
    importc: "ts_node_first_child_for_byte", header: headerApi.}
proc tsNodeFirstNamedChildForByte*(self: TSNode; byte: uint32): TSNode {.stdcall,
    importc: "ts_node_first_named_child_for_byte", header: headerApi.}
proc tsNodeDescendantCount*(self: TSNode): uint32 {.stdcall,
    importc: "ts_node_descendant_count", header: headerApi.}
proc tsNodeDescendantForByteRange*(self: TSNode; start: uint32; `end`: uint32): TSNode {.
    stdcall, importc: "ts_node_descendant_for_byte_range", header: headerApi.}
proc tsNodeDescendantForPointRange*(self: TSNode; start: TSPoint; `end`: TSPoint): TSNode {.
    stdcall, importc: "ts_node_descendant_for_point_range", header: headerApi.}
proc tsNodeNamedDescendantForByteRange*(self: TSNode; start: uint32; `end`: uint32): TSNode {.
    stdcall, importc: "ts_node_named_descendant_for_byte_range", header: headerApi.}
proc tsNodeNamedDescendantForPointRange*(self: TSNode; start: TSPoint; `end`: TSPoint): TSNode {.
    stdcall, importc: "ts_node_named_descendant_for_point_range", header: headerApi.}
proc tsNodeEdit*(self: ptr TSNode; edit: ptr TSInputEdit) {.stdcall,
    importc: "ts_node_edit", header: headerApi.}
proc tsNodeEq*(self: TSNode; other: TSNode): bool {.stdcall, importc: "ts_node_eq",
    header: headerApi.}
proc tsTreeCursorNew*(node: TSNode): TSTreeCursor {.stdcall,
    importc: "ts_tree_cursor_new", header: headerApi.}
proc tsTreeCursorDelete*(self: ptr TSTreeCursor) {.stdcall,
    importc: "ts_tree_cursor_delete", header: headerApi.}
proc tsTreeCursorReset*(self: ptr TSTreeCursor; node: TSNode) {.stdcall,
    importc: "ts_tree_cursor_reset", header: headerApi.}
proc tsTreeCursorResetTo*(dst: ptr TSTreeCursor; src: ptr TSTreeCursor) {.stdcall,
    importc: "ts_tree_cursor_reset_to", header: headerApi.}
proc tsTreeCursorCurrentNode*(self: ptr TSTreeCursor): TSNode {.stdcall,
    importc: "ts_tree_cursor_current_node", header: headerApi.}
proc tsTreeCursorCurrentFieldName*(self: ptr TSTreeCursor): cstring {.stdcall,
    importc: "ts_tree_cursor_current_field_name", header: headerApi.}
proc tsTreeCursorCurrentFieldId*(self: ptr TSTreeCursor): TSFieldId {.stdcall,
    importc: "ts_tree_cursor_current_field_id", header: headerApi.}
proc tsTreeCursorGotoParent*(self: ptr TSTreeCursor): bool {.stdcall,
    importc: "ts_tree_cursor_goto_parent", header: headerApi.}
proc tsTreeCursorGotoNextSibling*(self: ptr TSTreeCursor): bool {.stdcall,
    importc: "ts_tree_cursor_goto_next_sibling", header: headerApi.}
proc tsTreeCursorGotoPreviousSibling*(self: ptr TSTreeCursor): bool {.stdcall,
    importc: "ts_tree_cursor_goto_previous_sibling", header: headerApi.}
proc tsTreeCursorGotoFirstChild*(self: ptr TSTreeCursor): bool {.stdcall,
    importc: "ts_tree_cursor_goto_first_child", header: headerApi.}
proc tsTreeCursorGotoLastChild*(self: ptr TSTreeCursor): bool {.stdcall,
    importc: "ts_tree_cursor_goto_last_child", header: headerApi.}
proc tsTreeCursorGotoDescendant*(self: ptr TSTreeCursor;
                                goalDescendantIndex: uint32) {.stdcall,
    importc: "ts_tree_cursor_goto_descendant", header: headerApi.}
proc tsTreeCursorCurrentDescendantIndex*(self: ptr TSTreeCursor): uint32 {.stdcall,
    importc: "ts_tree_cursor_current_descendant_index", header: headerApi.}
proc tsTreeCursorCurrentDepth*(self: ptr TSTreeCursor): uint32 {.stdcall,
    importc: "ts_tree_cursor_current_depth", header: headerApi.}
proc tsTreeCursorGotoFirstChildForByte*(self: ptr TSTreeCursor; goalByte: uint32): int64 {.
    stdcall, importc: "ts_tree_cursor_goto_first_child_for_byte", header: headerApi.}
proc tsTreeCursorGotoFirstChildForPoint*(self: ptr TSTreeCursor; goalPoint: TSPoint): int64 {.
    stdcall, importc: "ts_tree_cursor_goto_first_child_for_point",
    header: headerApi.}
proc tsTreeCursorCopy*(cursor: ptr TSTreeCursor): TSTreeCursor {.stdcall,
    importc: "ts_tree_cursor_copy", header: headerApi.}
proc tsQueryNew*(language: ptr TSLanguage; source: cstring; sourceLen: uint32;
                errorOffset: ptr uint32; errorType: ptr TSQueryError): ptr TSQuery {.
    stdcall, importc: "ts_query_new", header: headerApi.}
proc tsQueryDelete*(self: ptr TSQuery) {.stdcall, importc: "ts_query_delete",
                                     header: headerApi.}
proc tsQueryPatternCount*(self: ptr TSQuery): uint32 {.stdcall,
    importc: "ts_query_pattern_count", header: headerApi.}
proc tsQueryCaptureCount*(self: ptr TSQuery): uint32 {.stdcall,
    importc: "ts_query_capture_count", header: headerApi.}
proc tsQueryStringCount*(self: ptr TSQuery): uint32 {.stdcall,
    importc: "ts_query_string_count", header: headerApi.}
proc tsQueryStartByteForPattern*(self: ptr TSQuery; patternIndex: uint32): uint32 {.
    stdcall, importc: "ts_query_start_byte_for_pattern", header: headerApi.}
proc tsQueryEndByteForPattern*(self: ptr TSQuery; patternIndex: uint32): uint32 {.
    stdcall, importc: "ts_query_end_byte_for_pattern", header: headerApi.}
proc tsQueryPredicatesForPattern*(self: ptr TSQuery; patternIndex: uint32;
                                 stepCount: ptr uint32): ptr TSQueryPredicateStep {.
    stdcall, importc: "ts_query_predicates_for_pattern", header: headerApi.}
proc tsQueryIsPatternRooted*(self: ptr TSQuery; patternIndex: uint32): bool {.stdcall,
    importc: "ts_query_is_pattern_rooted", header: headerApi.}
proc tsQueryIsPatternNonLocal*(self: ptr TSQuery; patternIndex: uint32): bool {.
    stdcall, importc: "ts_query_is_pattern_non_local", header: headerApi.}
proc tsQueryIsPatternGuaranteedAtStep*(self: ptr TSQuery; byteOffset: uint32): bool {.
    stdcall, importc: "ts_query_is_pattern_guaranteed_at_step", header: headerApi.}
proc tsQueryCaptureNameForId*(self: ptr TSQuery; index: uint32; length: ptr uint32): cstring {.
    stdcall, importc: "ts_query_capture_name_for_id", header: headerApi.}
proc tsQueryCaptureQuantifierForId*(self: ptr TSQuery; patternIndex: uint32;
                                   captureIndex: uint32): TSQuantifier {.stdcall,
    importc: "ts_query_capture_quantifier_for_id", header: headerApi.}
proc tsQueryStringValueForId*(self: ptr TSQuery; index: uint32; length: ptr uint32): cstring {.
    stdcall, importc: "ts_query_string_value_for_id", header: headerApi.}
proc tsQueryDisableCapture*(self: ptr TSQuery; name: cstring; length: uint32) {.
    stdcall, importc: "ts_query_disable_capture", header: headerApi.}
proc tsQueryDisablePattern*(self: ptr TSQuery; patternIndex: uint32) {.stdcall,
    importc: "ts_query_disable_pattern", header: headerApi.}
proc tsQueryCursorNew*(): ptr TSQueryCursor {.stdcall,
    importc: "ts_query_cursor_new", header: headerApi.}
proc tsQueryCursorDelete*(self: ptr TSQueryCursor) {.stdcall,
    importc: "ts_query_cursor_delete", header: headerApi.}
proc tsQueryCursorExec*(self: ptr TSQueryCursor; query: ptr TSQuery; node: TSNode) {.
    stdcall, importc: "ts_query_cursor_exec", header: headerApi.}
proc tsQueryCursorExecWithOptions*(self: ptr TSQueryCursor; query: ptr TSQuery;
                                  node: TSNode;
                                  queryOptions: ptr TSQueryCursorOptions) {.
    stdcall, importc: "ts_query_cursor_exec_with_options", header: headerApi.}
proc tsQueryCursorDidExceedMatchLimit*(self: ptr TSQueryCursor): bool {.stdcall,
    importc: "ts_query_cursor_did_exceed_match_limit", header: headerApi.}
proc tsQueryCursorMatchLimit*(self: ptr TSQueryCursor): uint32 {.stdcall,
    importc: "ts_query_cursor_match_limit", header: headerApi.}
proc tsQueryCursorSetMatchLimit*(self: ptr TSQueryCursor; limit: uint32) {.stdcall,
    importc: "ts_query_cursor_set_match_limit", header: headerApi.}
proc tsQueryCursorSetTimeoutMicros*(self: ptr TSQueryCursor; timeoutMicros: uint64) {.
    stdcall, importc: "ts_query_cursor_set_timeout_micros", header: headerApi.}
proc tsQueryCursorTimeoutMicros*(self: ptr TSQueryCursor): uint64 {.stdcall,
    importc: "ts_query_cursor_timeout_micros", header: headerApi.}
proc tsQueryCursorSetByteRange*(self: ptr TSQueryCursor; startByte: uint32;
                               endByte: uint32): bool {.stdcall,
    importc: "ts_query_cursor_set_byte_range", header: headerApi.}
proc tsQueryCursorSetPointRange*(self: ptr TSQueryCursor; startPoint: TSPoint;
                                endPoint: TSPoint): bool {.stdcall,
    importc: "ts_query_cursor_set_point_range", header: headerApi.}
proc tsQueryCursorNextMatch*(self: ptr TSQueryCursor; match: ptr TSQueryMatch): bool {.
    stdcall, importc: "ts_query_cursor_next_match", header: headerApi.}
proc tsQueryCursorRemoveMatch*(self: ptr TSQueryCursor; matchId: uint32) {.stdcall,
    importc: "ts_query_cursor_remove_match", header: headerApi.}
proc tsQueryCursorNextCapture*(self: ptr TSQueryCursor; match: ptr TSQueryMatch;
                              captureIndex: ptr uint32): bool {.stdcall,
    importc: "ts_query_cursor_next_capture", header: headerApi.}
proc tsQueryCursorSetMaxStartDepth*(self: ptr TSQueryCursor; maxStartDepth: uint32) {.
    stdcall, importc: "ts_query_cursor_set_max_start_depth", header: headerApi.}
proc tsLanguageCopy*(self: ptr TSLanguage): ptr TSLanguage {.stdcall,
    importc: "ts_language_copy", header: headerApi.}
proc tsLanguageDelete*(self: ptr TSLanguage) {.stdcall,
    importc: "ts_language_delete", header: headerApi.}
proc tsLanguageSymbolCount*(self: ptr TSLanguage): uint32 {.stdcall,
    importc: "ts_language_symbol_count", header: headerApi.}
proc tsLanguageStateCount*(self: ptr TSLanguage): uint32 {.stdcall,
    importc: "ts_language_state_count", header: headerApi.}
proc tsLanguageSymbolForName*(self: ptr TSLanguage; string: cstring; length: uint32;
                             isNamed: bool): TSSymbol {.stdcall,
    importc: "ts_language_symbol_for_name", header: headerApi.}
proc tsLanguageFieldCount*(self: ptr TSLanguage): uint32 {.stdcall,
    importc: "ts_language_field_count", header: headerApi.}
proc tsLanguageFieldNameForId*(self: ptr TSLanguage; id: TSFieldId): cstring {.stdcall,
    importc: "ts_language_field_name_for_id", header: headerApi.}
proc tsLanguageFieldIdForName*(self: ptr TSLanguage; name: cstring;
                              nameLength: uint32): TSFieldId {.stdcall,
    importc: "ts_language_field_id_for_name", header: headerApi.}
proc tsLanguageSupertypes*(self: ptr TSLanguage; length: ptr uint32): ptr TSSymbol {.
    stdcall, importc: "ts_language_supertypes", header: headerApi.}
proc tsLanguageSubtypes*(self: ptr TSLanguage; supertype: TSSymbol;
                        length: ptr uint32): ptr TSSymbol {.stdcall,
    importc: "ts_language_subtypes", header: headerApi.}
proc tsLanguageSymbolName*(self: ptr TSLanguage; symbol: TSSymbol): cstring {.stdcall,
    importc: "ts_language_symbol_name", header: headerApi.}
proc tsLanguageSymbolType*(self: ptr TSLanguage; symbol: TSSymbol): TSSymbolType {.
    stdcall, importc: "ts_language_symbol_type", header: headerApi.}
proc tsLanguageVersion*(self: ptr TSLanguage): uint32 {.stdcall,
    importc: "ts_language_version", header: headerApi.}
proc tsLanguageAbiVersion*(self: ptr TSLanguage): uint32 {.stdcall,
    importc: "ts_language_abi_version", header: headerApi.}
proc tsLanguageMetadata*(self: ptr TSLanguage): ptr TSLanguageMetadata {.stdcall,
    importc: "ts_language_metadata", header: headerApi.}
proc tsLanguageNextState*(self: ptr TSLanguage; state: TSStateId; symbol: TSSymbol): TSStateId {.
    stdcall, importc: "ts_language_next_state", header: headerApi.}
proc tsLanguageName*(self: ptr TSLanguage): cstring {.stdcall,
    importc: "ts_language_name", header: headerApi.}
proc tsLookaheadIteratorNew*(self: ptr TSLanguage; state: TSStateId): ptr TSLookaheadIterator {.
    stdcall, importc: "ts_lookahead_iterator_new", header: headerApi.}
proc tsLookaheadIteratorDelete*(self: ptr TSLookaheadIterator) {.stdcall,
    importc: "ts_lookahead_iterator_delete", header: headerApi.}
proc tsLookaheadIteratorResetState*(self: ptr TSLookaheadIterator; state: TSStateId): bool {.
    stdcall, importc: "ts_lookahead_iterator_reset_state", header: headerApi.}
proc tsLookaheadIteratorReset*(self: ptr TSLookaheadIterator;
                              language: ptr TSLanguage; state: TSStateId): bool {.
    stdcall, importc: "ts_lookahead_iterator_reset", header: headerApi.}
proc tsLookaheadIteratorLanguage*(self: ptr TSLookaheadIterator): ptr TSLanguage {.
    stdcall, importc: "ts_lookahead_iterator_language", header: headerApi.}
proc tsLookaheadIteratorNext*(self: ptr TSLookaheadIterator): bool {.stdcall,
    importc: "ts_lookahead_iterator_next", header: headerApi.}
proc tsLookaheadIteratorCurrentSymbol*(self: ptr TSLookaheadIterator): TSSymbol {.
    stdcall, importc: "ts_lookahead_iterator_current_symbol", header: headerApi.}
proc tsLookaheadIteratorCurrentSymbolName*(self: ptr TSLookaheadIterator): cstring {.
    stdcall, importc: "ts_lookahead_iterator_current_symbol_name",
    header: headerApi.}
type
  wasmEngineT {.importc: "TSWasmEngine", incompleteStruct, pure, header: headerApi.} = object
  TSWasmEngine* = wasmEngineT
  TSWasmStore* {.importc: "TSWasmStore", incompleteStruct, pure, header: headerApi.} = object
  TSWasmErrorKind* {.importc: "TSInputEncoding", header: headerApi, size: sizeof(cint).} = enum
    TSWasmErrorKindNone = 0, TSWasmErrorKindParse, TSWasmErrorKindCompile,
    TSWasmErrorKindInstantiate, TSWasmErrorKindAllocate
  TSWasmError* {.importc: "TSWasmError", header: headerApi, bycopy.} = object
    kind* {.importc: "kind".}: TSWasmErrorKind
    message* {.importc: "message".}: cstring



proc tsWasmStoreNew*(engine: ptr TSWasmEngine; error: ptr TSWasmError): ptr TSWasmStore {.
    stdcall, importc: "ts_wasm_store_new", header: headerApi.}
proc tsWasmStoreDelete*(a1: ptr TSWasmStore) {.stdcall,
    importc: "ts_wasm_store_delete", header: headerApi.}
proc tsWasmStoreLoadLanguage*(a1: ptr TSWasmStore; name: cstring; wasm: cstring;
                             wasmLen: uint32; error: ptr TSWasmError): ptr TSLanguage {.
    stdcall, importc: "ts_wasm_store_load_language", header: headerApi.}
proc tsWasmStoreLanguageCount*(a1: ptr TSWasmStore): csize_t {.stdcall,
    importc: "ts_wasm_store_language_count", header: headerApi.}
proc tsLanguageIsWasm*(a1: ptr TSLanguage): bool {.stdcall,
    importc: "ts_language_is_wasm", header: headerApi.}
proc tsParserSetWasmStore*(a1: ptr TSParser; a2: ptr TSWasmStore) {.stdcall,
    importc: "ts_parser_set_wasm_store", header: headerApi.}
proc tsParserTakeWasmStore*(a1: ptr TSParser): ptr TSWasmStore {.stdcall,
    importc: "ts_parser_take_wasm_store", header: headerApi.}
proc tsSetAllocator*(newMalloc: proc (a1: csize_t): pointer {.stdcall.}; newCalloc: proc (
    a1: csize_t; a2: csize_t): pointer {.stdcall.}; newRealloc: proc (a1: pointer;
    a2: csize_t): pointer {.stdcall.}; newFree: proc (a1: pointer) {.stdcall.}) {.
    stdcall, importc: "ts_set_allocator", header: headerApi.}