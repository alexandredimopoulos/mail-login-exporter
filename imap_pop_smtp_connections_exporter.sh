#!/usr/bin/bash

### If a specific domain list is needed, pass the domains as arguments:
### ./imap_pop_smtp_connections_exporter.sh domain1.fr domain2.com

# Docker detection (empty if Dovecot/Postfix are not running in containers)
DOVECOT=$(docker ps --filter "name=dovecot" --format '{{.Names}}' 2>/dev/null | head -n1)
POSTFIX=$(docker ps --filter "name=postfix" --format '{{.Names}}' 2>/dev/null | grep -v tlspol | head -n1)

if [ $# -eq 0 ]; then
	if [ -n "$DOVECOT" ]; then
		mapfile -t domaines < <(docker exec "$DOVECOT" doveadm user '*@*' | cut -d'@' -f2 | sort -u)
	else
		mapfile -t domaines < <(doveadm user '*@*' | cut -d'@' -f2 | sort -u)
	fi
else
	domaines=("$@")
fi

if [ -n "$DOVECOT" ]; then
	last5minutes=$( (docker logs --tail 20000 --since 5m "$DOVECOT"; docker logs --tail 20000 --since 5m "$POSTFIX") 2>&1 )
else
	last5minutes=$(journalctl -u postfix@-.service -u dovecot --since "5 minutes ago" --no-pager)
fi

#LOOKING UP IMAP/POP3 CONNECTIONS FOR EACH DOMAIN

for domain in "${domaines[@]}" ; do
connexions=$(grep -hE '(imap|pop3)-login: Login: user=' <<< "$last5minutes" \
		| sed -n 's/.*Login: user=<\([^>]*\)>.*/\1/p' \
		| grep "$domain" \
		| wc -l)
	connexions_IMAP_POP3_SMTP+="mail_connexions_POPIMAP_5m{domain=\"$domain\"} $connexions"$'\n'
done

#LOOKING UP SMTP CONNECTIONS FOR EACH DOMAIN

for domain in "${domaines[@]}" ; do
connexions=$(grep -hE 'sasl_username=' <<< "$last5minutes" \
		| sed -n 's/.*sasl_username=\([^, ]*\).*/\1/p' \
		| grep "$domain" \
		| wc -l)
	connexions_IMAP_POP3_SMTP+="mail_connexions_SMTP_5m{domain=\"$domain\"} $connexions"$'\n'
done

echo "$connexions_IMAP_POP3_SMTP" > /var/lib/node_exporter/textfile_collector/mailalerts.prom