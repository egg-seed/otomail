#
# Cookbook Name:: rbenv-ruby
# Recipe:: default
#
# Copyright 2015, YOUR_COMPANY_NAME
#
# All rights reserved - Do Not Redistribute
#

include_recipe "rbenv::default"
include_recipe "rbenv::ruby_build"
include_recipe "rbenv::rbenv_vars"

rbenv_ruby '2.3.1' do
  global true
end

rbenv_gem 'bundler' do # rbenv local 2.2.3 && gem install bundler
  ruby_version '2.3.1'
end

template '/home/vagrant/.gemrc' do
  source 'gemrc.erb'
  mode '0644'
  owner 'vagrant'
  group 'vagrant'
end

template '/home/vagrant/.bash_profile' do
  source 'bash_profile.erb'
  mode '0644'
  owner 'vagrant'
  group 'vagrant'
end

