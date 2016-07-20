class Api::MediaScaffoldsController < ApplicationController
  include ::Api

  def default_media
    # @media_scaffolds = MediaScaffold.enabled
    @media_scaffolds = MediaScaffold.all
  end

  def resource_params
    params.require(model_sym_name).permit(:name, :icon, :time_span, :max_characters, :email, :enable)
  end

end
