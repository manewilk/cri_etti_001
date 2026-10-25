#!/bin/bash
d=${1:?dau un folder}
mkdir -p "$d/partajat"
echo "secret" > "$d/secret.txt"
printf '#!/bin/bash\necho public\n' > "$d/public.sh"
chmod 600 "$d/secret.txt"
chmod 755 "$d/public.sh"
chmod 770 "$d/partajat"
