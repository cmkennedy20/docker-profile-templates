# Docker shorthand for Fedora Linux (bash)
# Install: mkdir -p ~/.bashrc.d && cp fedora-aliases.sh ~/.bashrc.d/ && . ~/.bashrc
# Requires: sudo dnf install moby-engine docker-cli docker-buildx docker-compose

# rmi => pass any keyword for an image and this will remove all images which match the input
alias rmi='docker_rmi'
# logs => pass any keyword from a container and this will tail the log stream from that container (CTRL + C to exit)
alias logs='docker_logs'
# grab => pass any keyword from a container and this will return the container id based on the input string
alias grab='grab_container'
# igrab => pass any keyword from an image and this will return the image id based on the input string
alias igrab='grab_image'
# dup => pass the docker compose file name and this will rebuild (if build is specified) and deploy all services in that compose file
alias dup='compose_up'
# ddown => pass the docker compose file name and this will destroy all services/networks in that compose file
alias ddown='compose_down'
# dex => pass any keyword from a container and this will execute a bash script inside of a container
alias dex='docker_exec'
# dexs => pass any keyword from a container and this will execute a shell script inside of a container
alias dexs='docker_execs'
# dgo => pass two arguments, the first is the docker compose name and the second is any keyword for the desired container and this will deploy a compose file and execute a bash script inside of the container
alias dgo='docker_go'
# drun => pass any keyword from an image and this will deploy an image with the entrypoint being a bash script
alias drun='run_container'
# druns => pass any keyword from an image and this will deploy an image with the entrypoint being a shell script
alias druns='run_containers'
# up => run this to refresh the repo metadata and upgrade all packages on a Fedora system
alias up='sudo dnf upgrade --refresh -y'
# ds => run ds to list all running containers on the current docker daemon
alias ds='docker ps'
# dk => pass any keyword from a container and this will kill the running container
alias dk='docker_kill'
# di => run di to list all images on the current docker daemon
alias di='docker images'
# cwd => run cwd to list the current working directory (similar to pwd) but it will escape all sensitive characters in Linux
alias cwd='printf "%q\n" "$(pwd)"'
# dcp => docker container prune shorthand
alias dcp='docker container prune'
# dip => docker image prune shorthand
alias dip='docker image prune'
# dvp => docker volume prune shorthand
alias dvp='docker volume prune'
# dprune => shorthand to purge all hanging resources in docker
alias dprune='docker_prune'

# The grab_* functions use --format because the default table layout differs
# between Docker releases. An empty keyword is rejected, as it would match everything.
function grab_container(){
 docker ps --format '{{.ID}} {{.Image}} {{.Names}}' | grep -- "${1:?keyword required}" | cut -f 1 -d " "
}

function grab_image(){
 docker images --format '{{.ID}} {{.Repository}}:{{.Tag}}' | grep -- "${1:?keyword required}" | cut -f 1 -d " "
}

# $(grab_*) is left unquoted on purpose: a keyword can match several ids
function docker_kill(){
 docker kill $(grab_container "$1")
}

function docker_rmi(){
 docker rmi $(grab_image "$1")
}

function docker_prune(){
 docker container prune -f
 docker image prune -f
 docker volume prune -f
 docker system prune -f
}

function docker_logs(){
 docker logs -f $(grab_container "$1")
}

function run_container(){
 docker run --entrypoint=/bin/bash -it $(grab_image "$1")
}

function run_containers(){
 docker run --entrypoint=/bin/sh -it $(grab_image "$1")
}

function compose_up(){
 docker compose -f "$1" up -d --build
}

function compose_down(){
 docker compose -f "$1" down
}

function docker_exec(){
 docker exec -it $(grab_container "$1") bash
}

function docker_execs(){
 docker exec -it $(grab_container "$1") sh
}

function docker_go(){
 compose_up "$1"
 docker_exec "$2"
}
