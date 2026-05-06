# frozen_string_literal: true

# default users
[
  {
    user_type: User.user_types[:user], email: 'rizky.budi121@gmail.com',
    first_name: 'rizqi_budi', last_name: 'Backend Team', username: 'rizqi_budi'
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
