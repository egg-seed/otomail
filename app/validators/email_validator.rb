class EmailValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return true if value.blank?
    unless value =~ /\A((?:[^@\s]{1,64})@(?:[^@\s]{4,255}))\z/
      record.errors[attribute] << (options[:message] || 'の形式が正しくありません')
    end
  end
end