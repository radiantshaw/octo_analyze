## Installation

1. Install [mise-en-place](https://mise.jdx.dev)
2. Install Ruby 3.4.4 (using mise-en-place above, or as a standalone)
3. Install [Ollama](https://ollama.com) for running the LLM locally
4. Git clone this repo on local and `cd` into it
5. Run `bin/setup --skip-server`
6. Create a `.env` file and refer to the **Environment variables** section to know what variables are available
7. After setting the correct environment variables in the `.env` file, run `bin/dev` to start the server
8. Also start the Ollama server by running `ollama serve` in a separate terminal
8. Refer to the **Testing** section to check the cURL commands for testing

## Environment Variables

Example environment variables from my local:

```
GITHUB_ACCESS_TOKEN=<your GitHub token>
NUMBER_OF_ISSUES_TO_SEND_LLM=5
OLLAMA_API_URL=http://localhost:11434/api/chat
OLLAMA_CONNECTION_OPEN_TIMEOUT=180
OLLAMA_CONNECTION_REQUEST_TIMEOUT=10000
```

`NUMBER_OF_ISSUES_TO_SEND_LLM` is the number of issues to send to the LLM. The app doesn't send all locally cached
issues as it takes a lot of time for the local LLM to generate a response. If however by chance, you're running this on
a super-computer, feel free to increase this number.

`OLLAMA_CONNECTION_OPEN_TIMEOUT` is the max timeout to open the connection to the server. `180` works good enough for
me (and it might also be toooooo much), but you may increase/decrease this according to what works best.

`OLLAMA_CONNECTION_REQUEST_TIMEOUT` is the max time it should take to generate the response. I've set this to `10000`,
which is essentially saying infinite. But you can play around this number.

`OLLAMA_MODEL` is the model to use. I tested with `llama3:latest` and it was taking anywhere between 5 and 15 minutes
to generate a response. With `tinyllama:latest`, and `NUMBER_OF_ISSUES_TO_SEND_LLM` set to `5`, it takes around 55
seconds. Feel free to tinker with this as well.

Whatever model you choose, make sure you pull them locally first with `ollama pull`.

## Testing via cURL

To scan the repo:

```sh
$ curl -X POST -d "repo=<repo-owner>/<repo-name>" http://localhost:3000/scan
```

This handles the case where the repo cannot be found.

To analyse the repo:

```sh
$ curl -X POST -d "repo=<repo-owner>/<repo-name>" -d "prompt=<your-prompt>" http://localhost:3000/analyze
```

This handles the case where the repo was not scanned beforehand. And also handles the case where the connection to the
Ollama server fails.

### Why SQLite as the chosen storage option?

Because it comes with Rails by default, has a very minor footprint, and allows me to use `ActiveRecord` (which is the
primary ORM for Rails).

### Prompts (to ChatGPT)

> How to specify the context in markdown so that it doesn't clash with GitHub's markdown?

> What are some low-size, fast models that I can use?

Prompt used to construct the final request for the LLM:

```
Here is a list of GitHub issues that are open for the #{repo} repo.

---

### <issue-title>

**URL:** <issue-url>

**Body:**

<issue-body>

---

### <second-issue-title>

**URL:** <second-issue-url>

**Body:**

<second-issue-body>

---

... and so on ...

---

And here's a prompt that you need to use to analyse it:
"""
<prompt-received-from-the-analyze-endpoint>
"""
```
