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
import k8s.api.core.v1 as core

schema RBAC:
    config: Config

    sa: core.ServiceAccount {
        metadata = {
            name = config.name
            namespace = config.namespace
            labels = config.labels
        }
    }
    # The rules come from config/rbac/role.yaml, which `make manifests` generates from the kubebuilder markers
    cluster_role: any = {
        apiVersion = "rbac.authorization.k8s.io/v1"
        kind = "ClusterRole"
        metadata = {
            name = config.name
            labels = config.labels
        }
        rules = yaml.decode(file.read("../config/rbac/role.yaml"))["rules"]
    }
    cluster_role_binding: any = {
        apiVersion = "rbac.authorization.k8s.io/v1"
        kind = "ClusterRoleBinding"
        metadata = {
            name = config.name
            labels = config.labels
        }
        roleRef = {apiGroup = "rbac.authorization.k8s.io", kind = "ClusterRole", name = config.name}
        subjects = [{kind = "ServiceAccount", name = config.name, namespace = config.namespace}]
    }
    leader_election_role: any = {
        apiVersion = "rbac.authorization.k8s.io/v1"
        kind = "Role"
        metadata = {
            name = "${config.name}-leader-election"
            namespace = config.namespace
            labels = config.labels
        }
        rules = [
            {apiGroups = [""], resources = ["configmaps"], verbs = ["get", "list", "watch", "create", "update", "patch", "delete"]}
            {apiGroups = ["coordination.k8s.io"], resources = ["leases"], verbs = ["get", "list", "watch", "create", "update", "patch", "delete"]}
            {apiGroups = [""], resources = ["events"], verbs = ["create", "patch"]}
        ]
    }
    leader_election_role_binding: any = {
        apiVersion = "rbac.authorization.k8s.io/v1"
        kind = "RoleBinding"
        metadata = {
            name = "${config.name}-leader-election"
            namespace = config.namespace
            labels = config.labels
        }
        roleRef = {apiGroup = "rbac.authorization.k8s.io", kind = "Role", name = "${config.name}-leader-election"}
        subjects = [{kind = "ServiceAccount", name = config.name, namespace = config.namespace}]
    }

render_rbac = lambda r: RBAC -> [any] {
    [
        r.sa
        r.cluster_role
        r.cluster_role_binding
        r.leader_election_role
        r.leader_election_role_binding
    ]
}
