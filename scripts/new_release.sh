STAMP=$(date +'%Y-%m-%d_%H-%M')
mkdir -p /srv/ekonia/releases/$STAMP/bin

# upload your new binaries into that bin/
# e.g. scp ekonia_*.x86_64 ekonia_*.pck root@server:/srv/ekonia/releases/$STAMP/bin/

# point beta → that release
ln -sfn /srv/ekonia/releases/$STAMP /srv/ekonia/beta
sudo systemctl restart master-beta gateway-beta world-beta@1
