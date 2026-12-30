<!--
Licensed to the Apache Software Foundation (ASF) under one
or more contributor license agreements.  See the NOTICE file
distributed with this work for additional information
regarding copyright ownership.  The ASF licenses this file
to you under the Apache License, Version 2.0 (the
"License"); you may not use this file except in compliance
with the License.  You may obtain a copy of the License at

  http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing,
software distributed under the License is distributed on an
"AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
KIND, either express or implied.  See the License for the
specific language governing permissions and limitations
under the License.
-->

# Release Process

`.github/workflows/ci.yaml` runs the tests and builds the image on pull requests and merges to `main`
(`us-central1-docker.pkg.dev/unity-data-gke-mgmt/container-repository/druid-operator:<sha>`). Merging does not deploy.

A release is a `v*` tag. Pushing one finds the image built for the tagged commit and patches the operator's
ApplicationSet in `ads-k2-apps` (`data-platform/druid-operator/app.yaml`) to that sha and image digest for `prd`.

The operator is deployed with the KCL module in `deployment/`, not the Helm chart. It renders the CRDs, RBAC and Deployment:
```bash
cd deployment && PARAM_IMAGE_VERSION=<tag> kcl run
```

## Workflow
All work happens on `main` (trunk-based). `master` is a read-only mirror of upstream (see `CONTRIBUTING.md`). Tags are cut from `main`, on a commit whose CI run has finished.

## Steps

### 1. Regenerate artifacts
After any changes to `apis/druid/v1alpha1/druid_types.go`:
```bash
make generate    # updates zz_generated.deepcopy.go
make manifests   # updates CRD YAMLs in config/crd/bases/ and chart/crds/
make api-docs    # updates docs/api_specifications/druid.md
```

### 2. Tag the release
```bash
git checkout main && git pull origin main
git tag <tag>
git push origin <tag>
```
The release run fails if no image exists for that commit, so wait for the merge's build to finish first.
