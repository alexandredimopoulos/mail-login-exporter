# imap_pop_smtp_connections_exporter.sh
 
Counts mail connections over the last 5 minutes per domain (IMAP/POP3 and SMTP) and writes them for Prometheus via node_exporter's textfile collector.
 
## Prerequisites
 
* Dovecot (`doveadm`) + Postfix, logs read with `journalctl` (units `dovecot` and `postfix@-.service`)
* Run as root (or a user allowed to read the journal and write in the textfile collector directory)
* node_exporter started with `--collector.textfile.directory=/var/lib/node_exporter/textfile_collector`
* **A crontab job, every 5 minutes (mandatory)**
## Installation
 
```bash
chmod +x /path/to/imap_pop_smtp_connections_exporter.sh
sudo crontab -e
```
 
Add:
 
```
*/5 * * * * /path/to/imap_pop_smtp_connections_exporter.sh >> /tmp/mailalerts.log 2>&1
```
 
Alternatively, create `/etc/cron.d/mail-exporter` (same line, with the user `root` added before the command):
 
```
*/5 * * * * root /path/to/imap_pop_smtp_connections_exporter.sh >> /tmp/mailalerts.log 2>&1
```
 
## Usage
 
By default, the script uses all the domains found with `doveadm`.
 
To target specific domains, pass them as arguments:
 
```bash
./imap_pop_smtp_connections_exporter.sh domain1.fr domain2.com
```
 
## Output
 
File: `/var/lib/node_exporter/textfile_collector/mailalerts.prom`
 
```
mail_connexions_POPIMAP_5m{domain="domaine.fr"} 12
mail_connexions_SMTP_5m{domain="domaine.fr"} 8
```
 
## Verify
 
Once all the steps are done, wait 5 minutes for cron to run the script (or run it manually: `sudo bash /path/to/imap_pop_smtp_connections_exporter.sh`).
 
Go to the machine's IP with the Prometheus port you chose, then use CTRL+F to search for the created metrics.
 