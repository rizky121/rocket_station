# frozen_string_literal: true

# default users
[
  {
    user_type: User.user_types[:user], email: 'frontend2@mail.com',
    first_name: 'alfredtakoi', last_name: 'Frontend Team', username: 'alfredtakoi'
  },
  {
    user_type: User.user_types[:user], email: 'admin1@mail.com',
    first_name: 'anna', last_name: 'Admin Team', username: 'anna'
  },
  {
    user_type: User.user_types[:user], email: 'backend5@mail.com',
    first_name: 'asepaldi', last_name: 'Backend Team', username: 'asepaldi'
  },
  {
    user_type: User.user_types[:owner], email: 'owner@mail.com',
    first_name: 'elvin', last_name: 'Owner', username: 'elvin'
  },
  {
    user_type: User.user_types[:user], email: 'backend4@mail.com',
    first_name: 'gesit_nur_pratama', last_name: 'Backend Team', username: 'gesit_nur_pratama'
  },
  {
    user_type: User.user_types[:user], email: 'backend2@mail.com',
    first_name: 'heqifatiha', last_name: 'Backend Team', username: 'heqifatiha'
  },
  {
    user_type: User.user_types[:user], email: 'backend1@mail.com',
    first_name: 'mhadzakaria', last_name: 'Backend Team', username: 'mhadzakaria'
  },
  {
    user_type: User.user_types[:user], email: 'frontend1@mail.com',
    first_name: 'rantieka', last_name: 'Frontend Team', username: 'rantieka'
  },
  {
    user_type: User.user_types[:user], email: 'rizky.budi121@gmail.com',
    first_name: 'rizqi_budi', last_name: 'Backend Team', username: 'rizqi_budi'
  },
  {
    user_type: User.user_types[:user], email: 'backend3@mail.com',
    first_name: 'SeptianMY', last_name: 'Backend Team', username: 'SeptianMY'
  }
].each do |user_data|
  _user = FactoryBot.create(:user,
    User.user_types[user_data[:user_type]], user_data.slice(:email, :first_name, :last_name, :username))
  # ::LinkedApp::SAMPLE_ICONS.each do |icon|
  #   file_icon = File.open(icon)
  #   FactoryBot.create(:linked_app, linkable: user, icon: file_icon)
  #   file_icon.close
  # end
end

FactoryBot.create_list(:user, 3, :confirmed, :with_linked_apps)
