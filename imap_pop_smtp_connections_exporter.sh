#!/usr/bin/bash

### If a specific domain list is needed, pass the domains as arguments:
### ./imap_pop_smtp_connections_exporter.sh domain1.fr domain2.com

if [ $# -eq 0 ]; then
	mapfile -t domaines < <(doveadm user '*@*' | cut -d'@' -f2 | sort -u)
else
	domaines=("$@")
fi

last5minutes=$(journalctl -u postfix@-.service -u dovecot --since "5 minutes ago" --no-pager)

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