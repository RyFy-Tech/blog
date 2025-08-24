run:
	hugo server --buildDrafts

production:
	hugo server --buildDrafts

new:
	hugo new content content/posts/$(date -u '+%Y-%m-%d-%H-%M')-.md

build:
	hugo
