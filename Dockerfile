FROM ubuntu:24.04
RUN apt-get update && apt-get install -y curl nodejs npm && \
    npm install -g @anthropic-ai/claude-code

RUN useradd -m claude
USER claude
WORKDIR /home/claude/workspace
