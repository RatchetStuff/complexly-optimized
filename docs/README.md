<div align="center">
<h1>Complexly Optimized</h1>
<p>Yet another optimization modpack based on my own philosophy. It's FOSS!</p>
<a href="https://github.com/RatchetStuff/complexly-optimized">GitHub</a>
|
<a href="https://modrinth.com/project/C5YzQQgW">Modrinth</a>
|
<a href="https://discord.gg/bV3wRykjbg">Discord</a>
</div>

What's This?
------------

This is a _(complex)_ optimization modpack based on my own philosophy! It's 
free, open-source, and mostly suckless! Inspired by 
[Simply Optimized](https://modrinth.com/project/BYfVnHa7), which is under 
public domain too.

Features
--------

- Tested performance mods with vanilla compatibility.
- Handpicked configs.
- Curated wiki pages.
- Distributions for different platforms.
- Minimal extra features, including:
  - Config Manager, to provide configs that will not replace user-made configs 
  on update. Supports updating configs to the latest provided by the modpack.
  - Crash Assistant (without annoyances), to make crashes easier to understand 
  and debug.
  - Dynamic FPS, to reduce usage in the background and uncap menu FPS.
  - No chat signing, without adding extra mods.

Development
-----------

### Container-based (recommended)

A `Dockerfile` is included in the repository which builds an image based on
Alpine Linux, containing `packwiz`, dependencies and other tools. Do bind-mount 
the repository to `/root/source` before developing.

It is recommended to use rootless Podman. Bind-mounting the repository to 
anywhere else is not supported, the `Dockerfile` is not designed for that.

### Shell-based

Various shell scripts written in `bash` are provided in the repository. Do 
install `bash` and `git`, then clone the repository through `git` before 
developing.

You may optionally install `just` to run the scripts through the provided 
`justfile`, which is a wrapper for said scripts.

Building
--------

Run `just build` or `just export` to build/export all versions. Add 
`--only <VERSION>` to export specific versions, for example, 
`--only mc1.16.5.fabric`. Otherwise, replace `just build|export` with 
`scripts/export.sh` from the root of the repository, they are functionally the 
same.
