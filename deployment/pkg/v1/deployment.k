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

import k8s.api.apps.v1 as apps

schema Deployment:
    config: Config

    # The instance label matches the Helm release this replaces: a Deployment selector cannot change in place
    _selector = {
        "app.kubernetes.io/name" = config.name
        "app.kubernetes.io/instance" = config.name
    }

    deployment: apps.Deployment {
        metadata = {
            name = config.name
            namespace = config.namespace
            labels = config.labels
        }
        spec = {
            # Leader election keeps a second replica idle, so one is enough
            replicas = 1
            selector.matchLabels = _selector
            template = {
                metadata.labels = _selector | config.labels
                spec = {
                    serviceAccountName = config.name
                    nodeSelector = config.node_selector
                    tolerations = config.tolerations
                    securityContext.runAsNonRoot = True
                    containers = [{
                        name = "manager"
                        image = config.image
                        command = ["/manager"]
                        args = ["--leader-elect"]
                        if config.watch_namespace:
                            env = [{name = "WATCH_NAMESPACE", value = config.watch_namespace}]
                        securityContext = {
                            allowPrivilegeEscalation = False
                            capabilities.drop = ["ALL"]
                        }
                        livenessProbe = {
                            httpGet = {path = "/healthz", port = 8081}
                            initialDelaySeconds = 15
                            periodSeconds = 20
                        }
                        readinessProbe = {
                            httpGet = {path = "/readyz", port = 8081}
                            initialDelaySeconds = 5
                            periodSeconds = 10
                        }
                        resources = {
                            requests = {cpu = "100m", memory = config.memory}
                            limits.memory = config.memory
                        }
                    }]
                    terminationGracePeriodSeconds = 10
                }
            }
        }
    }

render_deployment = lambda d: Deployment -> [any] {
    [
        d.deployment
    ]
}
