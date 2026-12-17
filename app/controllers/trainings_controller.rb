# frozen_string_literal: true

class TrainingsController < ProtectedController
  before_action :set_training, only: %i[show update destroy]

  # GET /trainings
  def index
    @trainings = current_user.trainings

    render json: @trainings
  end

  # GET /trainings/1
  def show
    render json: @training
  end

  # POST /trainings
  def create
    workout = current_user.workouts.find(training_params[:workout_id])
    exercise = Exercise.find(training_params[:exercise_id])

    @training = workout.trainings.build(exercise: exercise)

    if @training.save
      render json: @training, status: :created, location: @training
    else
      render json: @training.errors, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /trainings/1
  def update
    attributes = {}

    if training_params.key?(:workout_id)
      attributes[:workout] =
        current_user.workouts.find(training_params[:workout_id])
    end

    if training_params.key?(:exercise_id)
      attributes[:exercise] =
        Exercise.find(training_params[:exercise_id])
    end

    if @training.update(attributes)
      render json: @training
    else
      render json: @training.errors, status: :unprocessable_entity
    end
  end

  # DELETE /trainings/1
  def destroy
    @training.destroy
    head :no_content
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_training
    @training = current_user.trainings.find(params[:id])
  end

  # Only allow a trusted parameter "white list" through.
  def training_params
    params.require(:training).permit(:workout_id, :exercise_id)
  end
end
