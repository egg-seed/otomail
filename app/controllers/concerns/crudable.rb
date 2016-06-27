module CRUDable
  extend ActiveSupport::Concern

  included do
    before_action :set_resource, only: [:edit, :update, :destroy]
    before_action :set_resources, only:[:index]
    before_action :set_empty_resource, only:[:new]
    before_action :set_create_resource, only:[:create]
    before_action :set_model_var_name

    # def index
    # end

    def new
    end

    # def create
    #   if resource.save
    #   else
    #   end
    # end

    def edit

    end

    # def update
    #   # if resource.update_attributes(resource_params)
    #   #   respond_to do |format|
    #   #     format.html do
    #   #       flash[:success] = "#{message_title}の更新が完了しました。"
    #   #       redirect_to "/#{params['group']}/#{controller_name}"
    #   #     end
    #   #     format.json do
    #   #       render json: resource, status: :ok, location: "/#{params['group']}/#{controller_name}"
    #   #     end
    #   #   end
    #   # else
    #   #   respond_to do |format|
    #   #     format.html do
    #   #       render_file true, 'edit'
    #   #     end
    #   #     format.json { render json: resource.errors, status: :unprocessable_entity }
    #   #   end
    #   # end
    # end

    # def destroy
    #   authorize! :destroy, resource
    #   resource.destroy
    #   respond_to do |format|
    #     format.json { head :no_content }
    #   end
    # end

    private

    def message_title()
      title = ''
      if resource.try(:name)
        title = resource.name
      elsif resource.try(:title)
        title = resource.title
      end
      title
    end

    def resource
      instance_variable_get "@#{model_var_name}"
    end

    def resources
      instance_variable_get "@#{model_var_name.tableize}"
    end

    def set_empty_resource
      instance_variable_set "@#{model_var_name}", model_class.new
    end

    def set_create_resource
      instance_variable_set "@#{model_var_name}", model_class.new(resource_params)
    end

    def set_resources
      instance_variable_set "@#{model_var_name.tableize}", model_class.all
    end

    def set_resource
      instance_variable_set "@#{model_var_name}", model_class.find_by(id: params[:id])
    end

    def set_model_var_name
      instance_variable_set '@model_var_name', model_var_name
    end


    def model_sym_name
      model_var_name.to_sym
    end

    def model_var_name
      model_class.to_s.underscore
    end

    def model_class
      controller_name.classify.constantize
    end

    # 子供で必ず書く
    def resource_params
      raise 'resource_params can\'t be blank'
      # params.require(:client).permit(:visible, :job_id, :name, :email, :password, :sex, :address, :birthday, :tel)
    end

  end
end