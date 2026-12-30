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

## Setup
git remote add upstream <upstream-url>
git checkout -b main master
git push -u origin main
# GitHub: Settings → Branches → default branch → main
Branch protection and any required checks need to be set up on main.

## Keep master pristine
- Never commit to master. Only fast-forward it from upstream with git fetch upstream && git checkout master && git merge --ff-only upstream/master && git push origin master, or gh repo sync -b master.
- Pull upstream changes into your fork by merging or rebasing master into main on a regular schedule. Merging is safer if others share main.

## Contribute upstream
- Branch from master, not main: git checkout -b fix/foo master.
- If the fix started on main, git cherry-pick just those commits onto the new branch.
- Open the PR from that branch to upstream. If you branch from main, your fork-specific commits (for example the release v1.3.3 commit) go into the PR.
- After upstream merges it, the change returns to main on your next sync, so you don't need to do anything else.
