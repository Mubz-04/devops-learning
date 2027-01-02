# Python, GitHub Actions and Docker CI/CD Project

## Project overview

For this project, I created two GitHub Actions workflows. The first runs Python unit tests across three versions of Python. The second builds a Docker image and publishes it to Docker Hub.

The purpose was to understand how a Git push can trigger automated checks and how to trace a published image back to the code that produced it.

## What I built

| Component | Details |
|---|---|
| Automation platform | GitHub Actions |
| Trigger | Every push |
| Runner | `ubuntu-latest` |
| Python versions | 3.11, 3.12 and 3.13 |
| Testing framework | Python `unittest` |
| CI workflow | [ci.yaml](../.github/workflows/ci.yaml) |
| CD workflow | [docker-publish.yaml](../.github/workflows/docker-publish.yaml) |
| Image repository | [mubaruk04/cicd-test](https://hub.docker.com/r/mubaruk04/cicd-test/tags) |
| Image tag | Full Git commit SHA |

## How the workflows work

```text
Task 1 | Git push → Set up Python → Install dependencies → Run unit tests
Task 2 | Git push → Log in to Docker Hub → Build and tag image → Push image
```

Both workflows start independently. The Docker workflow can publish an image even if the Python tests fail.

## 1. Setting up the Python application

I placed [hello.py](task-1/hello.py), [test_hello.py](task-1/test_hello.py) and [requirements.txt](task-1/requirements.txt) in `cicd/task-1`. This kept the assignment separate from my earlier exercises.

## 2. Running the tests across three Python versions

I configured a matrix in [ci.yaml](../.github/workflows/ci.yaml) so I could run the same tests on three Python versions without writing three separate jobs.

```yaml
strategy:
  matrix:
    python-version: ['3.11', '3.12', '3.13']
```

Each job checks out the repository, sets up its Python version and installs dependencies. The test step runs these commands from the repository root.

```bash
cd cicd/task-1
python -m unittest -v
```

All three jobs passed in [run #14](https://github.com/Mubz-04/devops-learning/actions/runs/53028393433). The workflow finished in 15 seconds.

<details>
<summary>View Python CI workflow screenshot</summary>

<p><img src="screenshots/ci-pipeline.png" alt="Successful Python 3.11, 3.12 and 3.13 matrix jobs" width="800"></p>

</details>

## 3. Containerising the application

I created a separate [Python application](task-2/app.py) and [Dockerfile](task-2/Dockerfile) in `cicd/task-2`. I used this folder as the Docker build context so the build had access to the application files.

## 4. Connecting GitHub Actions to Docker Hub

I created a Docker Hub personal access token and added two repository secrets to GitHub Actions.

| Secret | Purpose |
|---|---|
| `DOCKERHUB_USERNAME` | Identifies my Docker Hub account |
| `DOCKERHUB_TOKEN` | Authenticates the workflow and allows it to push images |

## 5. Building and publishing the Docker image

I configured [docker-publish.yaml](../.github/workflows/docker-publish.yaml) to use the commit SHA as the image tag. The workflow then builds and pushes the image using the same reference for both commands.

```bash
docker build -t "$TAG" ./cicd/task-2
docker push "$TAG"
```

[Run #2](https://github.com/Mubz-04/devops-learning/actions/runs/53025668652) completed successfully after I fixed a missing quotation mark.

<details>
<summary>View Docker publishing workflow screenshot</summary>

<p><img src="screenshots/cd-pipeline.png" alt="Successful build-and-publish job for commit 320c5d8" width="800"></p>

</details>

## 6. Verifying the image on Docker Hub

After the workflow finished, I ran the following command in Codespaces.

```bash
git rev-parse HEAD
```

The full commit SHA matched the tag on Docker Hub. I could then use that tag to pull the exact build I had just published.

```bash
docker pull mubaruk04/cicd-test:320c5d8680033fff28688888c6597191057c0673
```

<details>
<summary>View Docker Hub image tag screenshot</summary>

<p><img src="screenshots/docker-hub.png" alt="Docker Hub image tagged with the commit SHA beginning 320c5d8" width="800"></p>

</details>

## Challenges and troubleshooting

The CI workflow installed dependencies in `cicd/task-1`, but the test step pointed to `cicd/task`. I corrected the path so both steps used the same directory.

During the [first Docker workflow run](https://github.com/Mubz-04/devops-learning/actions/runs/53025173989), the login and image build succeeded, but the shell reported an unexpected end of file. I checked the command immediately after the build and found a missing closing quotation mark. I corrected it to `docker push "$TAG"`, committed the change and verified the next run on Docker Hub.

## What I learned

- How a matrix lets me check Python compatibility with one job definition
- How to use the last successful command in a log to narrow down a failure
- Why building an image and publishing it are separate steps
- How a commit SHA helps me find an earlier image for a rollback

## Security considerations

- I stored the Docker Hub token in GitHub Actions secrets and referenced it by name in the workflow.
- The publishing job needs permission to push images. It does not need permission to delete them.

## Future improvements

- Run the Python checks on pull requests before merging changes.
- Add tests for the application in `task-2` and require them to pass before publishing.
- Limit Docker publishing to changes on `main` that affect the application or its workflow.
