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

schema Config:
    name: str = "druid-operator"
    namespace: str = name
    environment: str

    image_repository: str = "us-central1-docker.pkg.dev/unity-data-gke-mgmt/container-repository/druid-operator"
    # A "sha256:..." digest or a tag
    image_version: str
    image: str = "${image_repository}@${image_version}" if image_version.startswith("sha256:") else "${image_repository}:${image_version}"

    # Empty watches every namespace
    watch_namespace: str = ""

    compute_class: str = "data-services-standard"
    node_selector: {str:str} = {"cloud.google.com/compute-class" = compute_class}
    tolerations: [{str:str}] = [
        {effect = "NoSchedule", key = "gke.data.unity3d.com/tenant", operator = "Equal", value = "data-services"}
        {effect = "NoSchedule", key = "cloud.google.com/compute-class", operator = "Equal", value = compute_class}
    ]
    memory: str = "2048Mi"

    labels: {str:str} = {
        "app.kubernetes.io/name": name
        "environment": environment
    }

    check:
        environment in ["test", "prd"]
