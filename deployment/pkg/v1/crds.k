#
# Licensed to the Apache Software Foundation (ASF) under one
# or more contributor license agreements.  See the NOTICE file
# distributed with this work for additional information
# regarding copyright ownership.  The ASF licenses this file
# to you under the Apache License, Version 2.0 (the
# "License"); you may not use this file except in compliance
# with the License.  You may obtain a copy of the License at
#
#   http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing,
# software distributed under the License is distributed on an
# "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
# KIND, either express or implied.  See the License for the
# specific language governing permissions and limitations
# under the License.

import file
import yaml

# The generated CRDs are read from the repository, so these paths hold only when `kcl run` starts in deployment/
render_crds = lambda -> [any] {
    [
        *yaml.decode_all(file.read("../config/crd/bases/druid.apache.org_druids.yaml"))
        *yaml.decode_all(file.read("../config/crd/bases/druid.apache.org_druidingestions.yaml"))
    ]
}
