
if [ -z "$1" ]
then
    echo "You have to give the content a name"
    exit 1
fi

current_date=$(date -u '+%Y-%m-%d-%H-%M')
content_name=$(echo $@ | tr ' ' '-' | tr '[:upper:]' '[:lower:]')

hugo new content "content/posts/${current_date}-${content_name}.md"
