#
# Cookbook Name:: mariadb10
# Recipe:: default
#
# Copyright 2015, YOUR_COMPANY_NAME
#
# All rights reserved - Do Not Redistribute
#
# add the EPEL repo
# name = MariaDB
# MariaDB 10.1 CentOS repository list - created 2015-11-14 16:08 UTC
# http://mariadb.org/mariadb/repositories/
yum_repository 'mariadb' do
  description 'MariaDB 10.1 CentOS repository list - created 2015-11-14 16:08 UTC'
  baseurl  'http://yum.mariadb.org/10.1/centos7-amd64'
  gpgkey 'https://yum.mariadb.org/RPM-GPG-KEY-MariaDB'
  gpgcheck false
  action :create
end

package 'MariaDB-server' do
  action :install
  notifies :create, 'directory[/var/log/mysql]', :immediately
  # 設定ファイルを更新
  %w(server client).each do |name|
    notifies :create, "template[/etc/my.cnf.d/#{name}.cnf]"
  end
  notifies :create, 'directory[/var/log/mysql]', :immediately
end

package 'MariaDB-client' do
  action :install
end

package 'mariadb-devel' do
  action :install
end

directory '/var/log/mysql' do
  user 'mysql'
  group 'mysql'
  mode '0755'
  action :nothing
end

%w(server client).each do |name|
  template "/etc/my.cnf.d/#{name}.cnf" do
    source "#{name}.cnf.erb"
    mode '0644'
    owner 'root'
    group 'root'
    action :nothing
  end
end

service 'mariadb' do
  action [ :enable ]
  notifies :run, 'execute[change root password]', :immediately
  notifies :run, 'execute[secure install]', :immediately
  notifies :run, 'bash[create user and databases]', :immediately
  supports :status => true, :restart => true, :reload => true
end

execute 'change root password' do
  command '/usr/bin/mysqladmin -u root password \''+ node['mariadb']['server_root_password'] + '\''
  action :nothing
  not_if { node['mariadb']['server_root_password'].empty? }
end

execute 'secure install' do
  command "/usr/bin/mysqladmin -uroot -p#{node[:mariadb][:server_root_password]}" + '  drop test -f'
  action :nothing
end

# データベース用のスクリプトを作成した後でDBサーバを起動する。
template '/tmp/mariadb-schema.sql' do
  source 'mariadb-schema.erb'
  notifies :start, 'service[mariadb]', :immediately
end

# create user & databases
bash 'create user and databases' do
  code <<-EOS
  mysql -uroot #{'-h' + node[:mariadb][:host] unless node[:mariadb][:host].nil? || node[:mariadb][:host]=='localhost' } -p#{node[:mariadb][:server_root_password]} < /tmp/mariadb-schema.sql
  rm -rf /tmp/mariadb-schema.sql
  EOS
  action :nothing
end












