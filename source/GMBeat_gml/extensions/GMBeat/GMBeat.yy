{
  "$GMExtension": "",
  "%Name": "GMBeat",
  "androidactivityinject": null,
  "androidclassname": "GMBeat",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMBeat",
  "copyToTargets": -1,
  "description": "Music analysis for rhythm games and visualisers: beat maps, onsets, BPM, spectrum, pitch",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMBeat.ext",
      "final": "beat_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__beat_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__beat_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__beat_analyse_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_analyse_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__beat_analyse_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__beat_analyse_pcm",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_analyse_pcm",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__beat_analyse_pcm",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_job_progress",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} job\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_job_progress",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_job_progress",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_job_cancel",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} job\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_job_cancel",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_job_cancel",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_job_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_job_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_job_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_map_exists",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} map\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_map_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_map_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} map\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_map_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_map_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_map_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__beat_map_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} map\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__beat_map_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_map_beat_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} map\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_beat_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_map_beat_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_map_beat_time",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_beat_time",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_map_beat_time",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_map_beat_at",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} time\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_beat_at",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_map_beat_at",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__beat_map_position",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} time\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_position",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__beat_map_position",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_map_onset_count",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} lane\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_onset_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_map_onset_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_map_onset_time",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} lane\n@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_onset_time",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_map_onset_time",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_map_onset_strength",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} lane\n@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_onset_strength",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_map_onset_strength",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_map_onset_next",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} lane\n@param {Real} time\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_onset_next",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_map_onset_next",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_map_level",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} time\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_level",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_map_level",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_map_band",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} band\n@param {Real} time\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_band",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_map_band",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__beat_map_bands",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_bands",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__beat_map_bands",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__beat_map_spectrum",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_spectrum",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__beat_map_spectrum",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__beat_map_pitch",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} time\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_pitch",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__beat_map_pitch",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__beat_map_to_json",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {String}",
          "externalName": "__EXT_NATIVE__beat_map_to_json",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__beat_map_to_json",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_map_from_json",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_map_from_json",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_map_from_json",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_map_hash",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} map\n@returns {String}",
          "externalName": "__EXT_NATIVE__beat_map_hash",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_map_hash",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__beat_live_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_live_create",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__beat_live_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__beat_live_feed",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_live_feed",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__beat_live_feed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__beat_live_state",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} live\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_live_state",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__beat_live_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_live_band",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} live\n@param {Real} band\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_live_band",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_live_band",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__beat_live_bands",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_live_bands",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__beat_live_bands",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__beat_live_spectrum",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_live_spectrum",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__beat_live_spectrum",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__beat_live_pitch",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} live\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_live_pitch",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__beat_live_pitch",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_live_reset",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} live\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_live_reset",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_live_reset",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "beat_live_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} live\n@returns {Real}",
          "externalName": "__EXT_NATIVE__beat_live_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "beat_live_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMBeat_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMBeat_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMBeat_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMBeat_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMBeat_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMBeat_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMBeat.js",
          "name": "GMBeat.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMBeat.dll",
          "name": "GMBeat.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMBeat.dylib",
          "name": "libGMBeat.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMBeat.so",
          "name": "libGMBeat.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMBeat.xcframework",
      "embed": 0,
      "name": "GMBeat.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMBeat",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMBeat",
    "path": "folders/GMBeat.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}