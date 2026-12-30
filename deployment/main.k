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
import manifests
import pkg.v1 as operator

_config = operator.Config {
    environment = file.read_env("PARAM_ENVIRONMENT") or "test"
    namespace = file.read_env("PARAM_NAMESPACE") or "druid-operator"
    image_version = file.read_env("PARAM_IMAGE_VERSION") or "latest"
}

manifests.yaml_stream([
    *operator.render_crds()
    *operator.render_rbac(operator.RBAC {config = _config})
    *operator.render_deployment(operator.Deployment {config = _config})
], {ignore_private = True, ignore_none = True})
