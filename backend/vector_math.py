import numpy as np
def calculate_cosine_similarity(target_vector, matrix_vectors):
    target=np.asarray(target_vector,dtype=np.float32).reshape(-1)
    matrix=np.asarray(matrix_vectors,dtype=np.float32)
    if matrix.ndim==1: matrix=matrix.reshape(1,-1)
    if matrix.shape[1] != target.shape[0]: raise ValueError('Vector dimensions do not match')
    denom=np.linalg.norm(matrix,axis=1)*np.linalg.norm(target)
    denom=np.where(denom==0,1e-9,denom)
    return (matrix @ target)/denom
