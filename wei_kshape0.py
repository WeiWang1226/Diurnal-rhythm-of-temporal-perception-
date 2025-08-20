# -*- coding: utf-8 -*-
# @Time    : 2023/8/19 20:23
# @Author  : ww
# @File    : wei_shape.py
# @Software : PyCharm

"""
"""

import numpy as np
import pandas as pd
from tslearn.clustering import KShape
from tslearn.preprocessing import TimeSeriesScalerMeanVariance
import matplotlib.pyplot as plt
plt.figure(figsize=(8, 4))
from tslearn.clustering import silhouette_score
from tslearn.clustering import TimeSeriesKMeans
from tslearn.datasets import CachedDatasets
from tslearn.preprocessing import TimeSeriesScalerMeanVariance, \
    TimeSeriesResampler


"""
1.Data reading and pre-processing (sequence padding, making each sequence equal in length)
2. Calculate the silhouette coefficient and find the number of clusters k when the silhouette coefficient is maximum
3. Use the best number of clusters to get the sequence clustering labels
4. visualization, drawing elbow line to help check whether the number of clusters is reasonable, and drawing the clustering effect of different sequences.
"""

class Plot_Cluster_Time_Series(object):
    def __init__(self,data,seed):
        self.data=data
        self.seed=seed

    def fill_na_ts(self):
        data=self.data
        df_store = data[['item_id']].drop_duplicates()
        max_ds = str(data['date'].max())[:10].replace('-', '')
        min_ds = str(data['date'].min())[:10].replace('-', '')
        print('min time is : {},max time is : {}'.format(min_ds, max_ds))
        time_index = pd.date_range(min_ds, max_ds, freq='2H')
        time_index = pd.DataFrame(time_index)
        time_index.columns = ['ts_index']
        time_index['value'] = 1
        df_store['value'] = 1
        store_time_index = pd.merge(time_index, df_store, how='left', on='value')
        store_time_index.drop(columns='value', inplace=True)
        data['date'] = pd.to_datetime(data['date'])
        store_time_index['ts_index'] = pd.to_datetime(store_time_index['ts_index'])
        store_time_index.rename(columns={'ts_index': 'date'}, inplace=True)
        data_full = pd.merge(store_time_index, data, how='left', on=['date', 'item_id'])
        data_full['qty'] = data_full['qty'].fillna(0)
        data_full.fillna(0, inplace=True)
        return data_full

    def read_data(self):
        """
        :return: norm dataset and time series id
        """
        data = self.fill_na_ts()
        data=self.data
        multi_ts = data.sort_values(by=['item_id', 'date'], ascending=[1, 1])[['item_id', 'qty']]
        int_numer=multi_ts.shape[0] // multi_ts['item_id'].nunique()
        multi_ts=multi_ts.groupby('item_id').filter(lambda x: x['item_id'].count() ==int_numer)
        data_array = np.array(multi_ts[['qty']]).reshape(multi_ts['item_id'].nunique(),multi_ts.shape[0] // multi_ts['item_id'].nunique())
        ts_norm = TimeSeriesScalerMeanVariance(mu=0.0, std=1.0).fit_transform(data_array)
        #print (ts_norm,multi_ts['item_id'].unique()) #print the normalized data
        return ts_norm, multi_ts['item_id'].unique()


    def plot_elbow(self,data):
        """

        :param df:multi time series  type is np.array
        :return: elbow plot
        """
        distortions = []
        for i in range(2, 7):
            ks = KShape(n_clusters=i, n_init=5, verbose=True, random_state=self.seed)
            ks.fit(data)
            distortions.append(ks.inertia_)
        plt.plot(range(2, 7), distortions, marker='o')
        print('distortions:',distortions)
        plt.xlabel('Number of clusters')
        plt.ylabel('Distortion Line')
        plt.title("kshape")
        plt.show()

    def plot_elbowdtw(self, data):
        distortions = []
        for i in range(2, 7):
            ks = TimeSeriesKMeans(n_clusters=i, n_init=5, verbose=True, random_state=self.seed)
            ks.fit(data)
            distortions.append(ks.inertia_)
        plt.plot(range(2, 7), distortions, marker='o')
        print('DTW distortions:',distortions)
        plt.xlabel('Number of clusters')
        plt.ylabel('Distortion Line')
        plt.title("DTW-Kmeans")
        plt.show()


    def shape_score(self,data,labels,metric='dtw'):
        """

        :param df:
        :param labels:
        :param metric:
        :return:
        """
        score=silhouette_score(data,labels,metric)
        return score

    def kshape_silhouette_score(self, data):
        k_shape, k_score = [], []
        for i in range(2, 7):
            ks = KShape(n_clusters=i, n_init=5, verbose=True, random_state= self.seed)
            y_pred = ks.fit_predict(data)
            dists = ks._my_cross_dist(data)
            np.fill_diagonal(dists, 0)#This step is important, because the calculated distance matrix is only negative 8 times, not really zero yet, it has to be replaced, otherwise it will report an error
            score = silhouette_score(dists, y_pred, metric="precomputed")
            k_score.append(score)
            k_shape.append(i)
        dict_shape = dict(zip(k_shape, k_score))
        print('dict_shape:', dict_shape)
        best_shape = sorted(dict_shape.items(), key=lambda x: x[1], reverse=True)[0][0]  # based on the optimal silhouette_score
        print('best_shape :', best_shape)
        return k_score, best_shape

    def plot_kshape_sil(self, k_score):
        plt.plot(range(2, 7), k_score, marker='o')
        print('Silhouette score:',k_score)
        plt.xlabel('Number of clusters')
        plt.ylabel('Silhouette score')
        plt.show()


    def cal_k_shape(self,data,num_cluster):
        """
        use best of cluster
        :param df: time series dataset
        :param num_cluster:
        :return:cluster label
        """
        ks = KShape(n_clusters=num_cluster, n_init=1, verbose=True, random_state=self.seed)
        y_pred = ks.fit_predict(data)
        return y_pred


    def plot_best_shape(self,data,num_cluster):
        """
        time series cluster plot
        :param df:
        :param num_cluster:
        :return:
        """
        ks = KShape(n_clusters=num_cluster, n_init=1, verbose=True, random_state=self.seed)
        y_pred = ks.fit_predict(data)
        print (y_pred)
        xl=[7,9,11,13,15,17,19,21,23]
        #clolormap=['blue', 'green', 'red', 'cyan', 'magenta', 'yellow', 'black', 'purple', 'pink', 'brown', 'orange', 'teal', 'coral', 'lightblue', 'lime', 'lavender', 'turquoise', 'darkgreen', 'tan', 'salmon', 'gold']
        for yi in range(num_cluster):
            for xx in data[y_pred == yi]:
                plt.plot(xl,xx.ravel(), alpha=.8)
            plt.plot(xl,ks.cluster_centers_[yi].ravel(), "r-")
            print(ks.cluster_centers_[yi].ravel()) #print the centroids
            plt.legend(('1','2','3','4','5','6','7','8','9','10','11','12','13','14','15','16','17'), loc='upper right')
            plt.text(0.55, 0.85, 'Cluster %d' % (yi + 1),
                     transform=plt.gca().transAxes)
            plt.tight_layout()
            plt.show()


def main():
    seed = 666
    data = pd.read_csv('/Users/wei/Desktop/time_series_data_mining-master/cluster_wei/Tsclustering/wei2.csv', delimiter=';')
    data = data[['item_id', 'qty', 'date']]
    print(data.head())
    pcts=Plot_Cluster_Time_Series(data,seed)
    input_df, multi_id = pcts.read_data()
    k_score, best_shape = pcts.kshape_silhouette_score(input_df)
    # k_shape, k_score = [], []
    # for i in range(2, 7):
    #     shape_pred = pcts.cal_k_shape(input_df,i)
    #     print(shape_pred)
    #     score = pcts.shape_score(input_df,shape_pred)
    #     k_score.append(score)
    #     k_shape.append(i)

    # dict_shape = dict(zip(k_shape, k_score))
    # print('dict_shape:',dict_shape)
    # best_shape = sorted(dict_shape.items(), key=lambda x: x[1], reverse=True)[0][0]# based on the optimal silhouette_score
    # print('best_shape :',best_shape)
    pcts.plot_kshape_sil(k_score)
    fin_label = pcts.cal_k_shape(input_df,best_shape)

    fin_cluster = pd.DataFrame({"id": multi_id, "cluster_label": fin_label})
    pcts.plot_best_shape(input_df,best_shape)
    pcts.plot_elbow(input_df)
    pcts.plot_elbowdtw(input_df)


  # Euclidean k-means
    print("Euclidean k-means")
    km = TimeSeriesKMeans(n_clusters=4, verbose=True, random_state=seed)
    y_pred = km.fit_predict(input_df)
    print (y_pred)
    plt.figure()
    for yi in range(4):
        plt.subplot(3, 4, yi + 1)
        for xx in input_df[y_pred == yi]:
            plt.plot(xx.ravel(), "k-", alpha=.2)
        plt.plot(km.cluster_centers_[yi].ravel(), "r-")
        print(km.cluster_centers_[yi].ravel()) #print the centroids
        plt.xlim(0, 10)
        plt.ylim(-4, 4)
        plt.text(0.55, 0.85,'Cluster %d' % (yi + 1),
                 transform=plt.gca().transAxes)
        if yi == 1:
            plt.title("Euclidean $k$-means")
    # DBA-k-means
    print("DBA k-means")
    dba_km = TimeSeriesKMeans(n_clusters=4,
                              n_init=2,
                              metric="dtw",
                              verbose=True,
                              max_iter_barycenter=10,
                              random_state=seed)
    y_pred = dba_km.fit_predict(input_df)
    print (y_pred)
    for yi in range(4):
        plt.subplot(3, 4, 5 + yi)
        for xx in input_df[y_pred == yi]:
            plt.plot(xx.ravel(), "k-", alpha=.2)
        plt.plot(dba_km.cluster_centers_[yi].ravel(), "r-")
        print(dba_km.cluster_centers_[yi].ravel()) #print the centroids
        plt.xlim(0, 10)
        plt.ylim(-4, 4)
        plt.text(0.55, 0.85,'Cluster %d' % (yi + 1),
                 transform=plt.gca().transAxes)
        if yi == 1:
            plt.title("DBA $k$-means")

    # Soft-DTW-k-means
    print("Soft-DTW k-means")
    sdtw_km = TimeSeriesKMeans(n_clusters=4,
                               metric="softdtw",
                               metric_params={"gamma": .01},
                               verbose=True,
                               random_state=seed)
    y_pred = sdtw_km.fit_predict(input_df)
    print(y_pred)
    for yi in range(4):
        plt.subplot(3, 4, 9 + yi)
        for xx in input_df[y_pred == yi]:
            plt.plot(xx.ravel(), "k-", alpha=.2)
        plt.plot(sdtw_km.cluster_centers_[yi].ravel(), "r-")
        print(sdtw_km.cluster_centers_[yi].ravel()) #print the centroids
        plt.xlim(0, 10)
        plt.ylim(-4, 4)
        plt.text(0.55, 0.85,'Cluster %d' % (yi + 1),
                 transform=plt.gca().transAxes)
        if yi == 1:
            plt.title("Soft-DTW $k$-means")

    plt.tight_layout()
    plt.show()

    return fin_cluster

if __name__ == '__main__':
    fin_cluster = main()
    #
    fin_cluster.to_excel('/Users/wei/Desktop/time_series_data_mining-master/k_shape_result32.xlsx',index=False)
