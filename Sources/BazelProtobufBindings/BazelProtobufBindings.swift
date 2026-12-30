// Copyright (c) 2025 Spotify AB.
//
// Licensed to the Apache Software Foundation (ASF) under one
// or more contributor license agreements.  See the NOTICE file
// distributed with this work for additional information
// regarding copyright ownership.  The ASF licenses this file
// to you under the Apache License, Version 2.0 (the
// "License"); you may not use this file except in compliance
// with the License.  You may obtain a copy of the License at
//
// http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing,
// software distributed under the License is distributed on an
// "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
// KIND, either express or implied.  See the License for the
// specific language governing permissions and limitations
// under the License.

import Foundation

package enum BazelProtobufBindings {
    package static func parseActionGraph(data: Data) throws -> Analysis_ActionGraphContainer {
        var graph = try Analysis_ActionGraphContainer(serializedBytes: data)
        for index in graph.targets.indices {
            graph.targets[index].label = decodingDoubleEncodedUTF8(graph.targets[index].label)
        }
        for index in graph.actions.indices {
            graph.actions[index].arguments = graph.actions[index].arguments.map(decodingDoubleEncodedUTF8)
        }
        return graph
    }

    package static func parseCqueryResult(data: Data) throws -> Analysis_CqueryResult {
        try Analysis_CqueryResult(serializedBytes: data)
    }

    /// `aquery --output=proto` encodes non-ASCII strings twice: Bazel holds UTF-8 bytes as Latin-1 characters
    /// and writes those characters as UTF-8. The compiler then can't find the file and indexing fails for the whole module.
    /// Strings that aren't double encoded are returned as they are, so this is safe with a Bazel that has the fix
    /// (https://github.com/bazelbuild/bazel/pull/32115). Remove it once every supported Bazel does.
    static func decodingDoubleEncodedUTF8(_ string: String) -> String {
        guard string.utf8.contains(where: { $0 >= 0x80 }) else { return string }
        var bytes: [UInt8] = []
        for scalar in string.unicodeScalars {
            guard let byte = UInt8(exactly: scalar.value) else { return string }
            bytes.append(byte)
        }
        return String(bytes: bytes, encoding: .utf8) ?? string
    }
}
